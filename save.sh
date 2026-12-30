#!/bin/bash

# ==============================================================================
# CONFIGURATION
# ==============================================================================
CONTAINER_NAME="cloud-pc-kde"
IMAGE_NAME="my-custom-pc:latest"

CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

show_banner() {
    echo -e "${CYAN}==========================================${NC}"
    echo -e "${CYAN}  yourpc auto-save & snapshot${NC}"
    echo -e "${CYAN}==========================================${NC}"
}

commit_now() {
    if ! [ "$(docker ps -q -f name=${CONTAINER_NAME})" ]; then
        echo -e "${RED}[-] '${CONTAINER_NAME}' isn't running rn...${NC}"
        return 1
    fi

    echo -e "[$(date +'%T')] ${YELLOW}[*] saving yourpc to '${IMAGE_NAME}'...${NC}"
    docker commit ${CONTAINER_NAME} ${IMAGE_NAME} >/dev/null 2>&1

    if [ $? -eq 0 ]; then
        echo -e "[$(date +'%T')] ${GREEN}  yippie it saved${NC}"
        # Update startup.sh to use the saved image on next launch
        if [ -f "startup.sh" ]; then
            sed -i "s|^IMAGE=.*|IMAGE=\"${IMAGE_NAME}\"|" startup.sh 2>/dev/null
        fi
        return 0
    else
        echo -e "[$(date +'%T')] ${RED}[-] uh oh failed to save container state.${NC}"
        return 1
    fi
}

start_auto_save() {
    show_banner
    echo "  pick an auto-save interval in minutes (default: 12)"

    while true; do
        read -p "  interval [10-15]: " INTERVAL_MIN
        INTERVAL_MIN=${INTERVAL_MIN:-12}

        if [[ "$INTERVAL_MIN" =~ ^[1-9][0-9]*$ ]]; then
            break
        fi
        echo -e "${RED}[-] pls enter a positive whole number (no negatives, zero, or letters).${NC}"
    done

    # Convert minutes to seconds
    INTERVAL_SEC=$((INTERVAL_MIN * 60))

    echo ""
    show_banner
    echo -e "${GREEN}  yippie auto-save is on${NC}"
    echo -e "  saving every: ${YELLOW}${INTERVAL_MIN} mins${NC}"
    echo -e "${CYAN}------------------------------------------${NC}"
    echo -e "  Stop loop:    Ctrl+C"
    echo -e "${CYAN}==========================================${NC}"

    # First immediate save
    commit_now

    # Periodic loop
    while true; do
        sleep ${INTERVAL_SEC}
        echo -e "\n${CYAN}------------------------------------------${NC}"
        commit_now
    done
}

# ==============================================================================
# MAIN MENU
# ==============================================================================
chmod +x "$0" 2>/dev/null

show_banner
echo "  pick a mode:"
echo -e "  ${GREEN}1)${NC} auto-save loop (keeps saving every 10-15 mins)"
echo -e "  ${GREEN}2)${NC} save once (quick snapshot)"
echo -e "  ${GREEN}3)${NC} exit"
echo -e "${CYAN}------------------------------------------${NC}"
read -p "  choice [1-3]: " choice

case $choice in
    1)
        start_auto_save
        ;;
    2)
        show_banner
        commit_now
        ;;
    3)
        echo ""
        echo "  bye!! thanks for using yourpc :)"
        exit 0
        ;;
    *)
        echo ""
        echo -e "${RED}[-] invalid option (use 1-3).${NC}"
        exit 1
        ;;
esac
