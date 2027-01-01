#!/bin/bash

# exit when any command fails
set -e

# Export env vars
export $(grep -v '^#' .env | xargs)

# Define existing services we can run
allowed_services=("all" "vpn" "seedbox" "media" "streaming")
allowed_torrent_clients=("rtorrent")

function boot() {

  init_docker_compose_files;

  case $1 in

    run)
      services=$2;
      run $services
      ;;

    stop)
      services=$2;
      stop $services
      ;;

    restart)
      services=$2;
      stop $services
      run $services
      ;;

    logs)
      services=$2;
      logs $services
      ;;

    update)
      services=$2;
      update $services
      ;;

    *)
      help
      ;;
  esac
}

# Start services
function run() {

  init_folders;

  if [[ $services == '' ]]; then
    services='all';
  fi

  validate_services $services;

  containers=$(get_containers $services);

  command=$(get_docker_compose_command);

  check_passwords "$containers";

  eval "${command} up -d ${containers}";
}

# Stop services
function stop() {

  if [[ $services == '' ]]; then
    services='all';
  fi

  validate_services $services;

  containers=$(get_containers $services);

  command=$(get_docker_compose_command);

  eval "${command} stop ${containers} && ${command} rm -f ${containers}";
}

# display container logs
function logs() {
  if [[ $1 == '' ]]; then
    containers=$(get_containers all)
  else
    containers=$(get_containers $1)
  fi
  command=$(get_docker_compose_command)
  eval "${command} logs -f ${containers}"
}


# Download or build the latest images, then recreate the containers
function update() {

  init_folders;

  if [[ $services == '' ]]; then
    services='all';
  fi

  validate_services $services;

  containers=$(get_containers $services);

  command=$(get_docker_compose_command);

  check_passwords "$containers";

  eval "${command} pull --ignore-buildable ${containers} && ${command} up -d --build ${containers}";
}

 # Check if services is exists
function validate_services() {

  services_arr=$(echo $1 | tr "," "\n")

  for service in $services_arr
  do
    if [[ ! " ${allowed_services[*]} " =~ " ${service} " ]]; then
        echo "Unknown service [$service]" >&2
        exit 1;
    fi
  done
}


function init_docker_compose_files() {

  COMPOSE_FILE="docker-seedbox-services.yml";
  COMPOSE_FILE="${COMPOSE_FILE}:docker-vpn-service.yml";
  COMPOSE_FILE="${COMPOSE_FILE}:docker-local-services.yml";
  COMPOSE_FILE="${COMPOSE_FILE}:docker-streaming-services.yml";

  export COMPOSE_FILE=$COMPOSE_FILE;
}

function get_containers() {

  # Check if torrent client exists
  if [[ ! " ${allowed_torrent_clients[*]} " =~ " $TORRENT_CLIENT " ]]; then
      echo "Unknown torrent client [$TORRENT_CLIENT]" >&2
      exit 1;
  fi

  VPN_CONTAINERS='vpn';
  MEDIA_CONTAINERS='samba filebrowser';
  STREAMING_CONTAINERS='jellyfin';
  SEEDBOX_VPN_CONTAINERS="flood-vpn $TORRENT_CLIENT-vpn";
  SEEDBOX_STANDALONE_CONTAINERS="flood-standalone $TORRENT_CLIENT-standalone";

  services_arr=$(echo $1 | tr "," "\n");

  CONTAINERS='';

  for service in $services_arr
  do
    # Check if services is exists
    if [[ ! " ${allowed_services[*]} " =~ " ${service} " ]]; then
        echo "Unknown service [$service]" >&2
        exit 1;
    fi

    # Map service to docker-compose file
    if [[ $service == 'all' ]]; then

      if [[ $ENABLE_VPN == 'true' ]]; then
        CONTAINERS="${CONTAINERS} ${VPN_CONTAINERS} ${SEEDBOX_VPN_CONTAINERS} ${MEDIA_CONTAINERS} ${STREAMING_CONTAINERS}"
      else
        CONTAINERS="${CONTAINERS} ${SEEDBOX_STANDALONE_CONTAINERS} ${MEDIA_CONTAINERS} ${STREAMING_CONTAINERS}"
      fi
    fi

    if [ $service == "vpn" ] && [ $ENABLE_VPN == 'true' ]; then
       CONTAINERS="${CONTAINERS} ${VPN_CONTAINERS}";
    fi

    if [[ $service == "seedbox" ]]; then

      if [[ $ENABLE_VPN == 'true' ]]; then
        CONTAINERS="${CONTAINERS} ${VPN_CONTAINERS} ${SEEDBOX_VPN_CONTAINERS}"
      else
        CONTAINERS="${CONTAINERS} ${SEEDBOX_STANDALONE_CONTAINERS}"
      fi
    fi

    if [[ $service == "media" ]]; then
      CONTAINERS="${CONTAINERS} ${MEDIA_CONTAINERS}";
    fi

    if [[ $service == "streaming" ]]; then
          CONTAINERS="${CONTAINERS} ${STREAMING_CONTAINERS}";
        fi
  done

  # Without any container name, docker compose would act on every service
  if [[ -z "${CONTAINERS// }" ]]; then
    echo "Nothing to do for [$1] (ENABLE_VPN=$ENABLE_VPN)" >&2
    exit 1;
  fi

  echo $CONTAINERS;
}

function get_docker_compose_command() {

  if docker compose version &> /dev/null
  then
      echo "docker compose"
      exit
  fi

  if command -v docker-compose &> /dev/null
  then
      echo "docker-compose"
      exit
  fi

  echo "docker compose is not installed" >&2;

  exit 1;
}

# The file sharing services must not start without a password
function check_passwords() {

  if [[ " $1 " =~ " samba " && -z "$SAMBA_PASSWORD" ]]; then
    echo "SAMBA_PASSWORD must be set in .env" >&2
    exit 1;
  fi

  if [[ " $1 " =~ " filebrowser " && ( -z "$WEB_BROWSER_PASSWORD" || "$WEB_BROWSER_PASSWORD" == "admin" ) ]]; then
    echo "WEB_BROWSER_PASSWORD must be set in .env, and not be \"admin\"" >&2
    exit 1;
  fi
}

function init_folders() {

  mkdir -p ${BASE_PATH}/data
  mkdir -p ${BASE_PATH}/data/filebrowser-quantum
  mkdir -p ${BASE_PATH}/data/samba
  mkdir -p ${BASE_PATH}/data/jellyfin
  mkdir -p ${BASE_PATH}/data/flood
  mkdir -p ${BASE_PATH}/data/rtorrent/sessions
  mkdir -p ${BASE_PATH}/logs
  mkdir -p ${BASE_PATH}/vpn
  mkdir -p ${DOWNLOAD_FOLDER_PATH}

  # Without this file, the jellyfin image only binds "::", which hides the DLNA server
  if [[ ! -f "${BASE_PATH}/data/jellyfin/network.xml" ]]; then
    cat > "${BASE_PATH}/data/jellyfin/network.xml" <<EOF
<?xml version="1.0" encoding="utf-8"?>
<NetworkConfiguration xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema">
  <EnableIPv6>true</EnableIPv6>
  <LocalNetworkAddresses />
</NetworkConfiguration>
EOF
  fi
}


function help() {

  # Display Help
cat <<EOF

  Manage seedbox services

  Syntax: seedbox [...option]
  options :
    run     [all|vpn|seedbox|media|streaming]      Run services         | comma separated list of services
    stop    [all|vpn|seedbox|media|streaming]      Stop all services    | comma separated list of services
    restart [all|vpn|seedbox|media|streaming]      Restart all services | comma separated list of services
    update  [all|vpn|seedbox|media|streaming]      Update images        | comma separated list of services
    logs    [all|vpn|seedbox|media|streaming]      Follow logs          | comma separated list of services

EOF
}

boot $@;