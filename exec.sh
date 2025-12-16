#!/bin/bash

source variables

export AZURE_SUBSCRIPTION_ID=$AZ_SUBSCRIPTION_ID
export AZURE_CLIENT_ID=$AZ_CLIENT_ID
export AZURE_SECRET=$AZ_SECRET
export AZURE_TENANT=$AZ_TENANT

export VMWARE_HOST=$vSPHERE_HOST
export VMWARE_USER=$vSPHERE_USER
export VMWARE_PASSWORD=$vSPHERE_PASSWORD

Inv=''
Play=''

get_inventory(){
# Choose the inventory 
InventotyList=(./inventory/*.yml)
PS3='Choose your Inventory : '
select opt in "${InventotyList[@]}" "Quit"; do
    case "$REPLY" in
        $((${#InventotyList[@]}+1))) echo "Goodbye!"; exit;;
    esac
    [ $REPLY -gt $((${#InventotyList[@]}+1)) -o "$REPLY" -lt 1 ] && echo "Invalid selection" || break
done

Inv=${InventotyList[(($REPLY-1))]}
unset REPLY
}

running_inventory(){
    echo "Running Ansible INVENTORY: $Inv"
    ansible-inventory -i "$Inv" --list -vvv
}

export_inventory(){
    echo "Exporting INVENTORY: $Inv"

    ansible all -i "$Inv" -m debug -a "msg='{{ inventory_hostname }} {{ guest.ipAddress }}'" --one-line 
}
#  oracleLinux8_64Guest other3xLinux64Guest oracleLinux64Guest centos8_64Guest centos7_64Guest centos64Guest
running_ping(){
    echo "Running Ansible PING for INVENTORY: $Inv"
    # ansible all -m ping -i "$Inv"  --extra-vars "{ansible_python_interpreter: '/usr/bin/python', ansible_ssh_user: '$ssh_user'}" --one-line 
    ansible-playbook ./playbooks/ping.yml -i "$Inv"  --extra-vars "{host: 'all', ansible_ssh_user: '$ansible_ssh_user',ansible_ssh_password: '$ansible_ssh_password'}" 

}

get_playbook(){
# Choose the playbook 
PlaybookList=(./playbooks/*.yml)
PS3='Choose your Playbook : '
select opt in "${PlaybookList[@]}" "Quit"; do
    case "$REPLY" in
        $((${#PlaybookList[@]}+1))) echo "Goodbye!"; exit;;
    esac
    [ $REPLY -gt $((${#PlaybookList[@]}+1)) -o "$REPLY" -lt 1 ] && echo "Invalid selection" || break
done

Play=${PlaybookList[(($REPLY-1))]}
unset REPLY
}


running_playbook(){
echo "Running Ansible PLAYBOOK: $Play for INVENTORY: $Inv"

ansible-playbook "$Play" -i "$Inv" -t "install" --extra-vars "ansible_ssh_pass=$ANSIBLE_PASS"  -vvv
}





while true ; do
    case "$1" in
        -i )
            get_inventory
            running_inventory
            break
        ;;
        -e )
            get_inventory
            export_inventory
            break
        ;;
        -p )
            get_inventory
            running_ping
            break
        ;;
        -h )
            echo "Helper Script for local development and ad hoc executions"
            echo ""
            echo "No flags to choose inventory and playbook to run"
            echo "-i flag to choose inventory and run"
            echo "-p flag to choose inventory and ping all hosts"
            echo "-h flag to see all options"
            break
        ;;
        *)
            get_inventory
            get_playbook
            running_playbook

            break
        ;;
    esac 
done;

