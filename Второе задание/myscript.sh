#!/usr/bin/env bash

# Variables
file=/var/users
shell=/sbin/nologin

# Checking root permissions
if [ "$(id -u)" != 0 ]
then
  echo root permissions required >&2
  exit 1
fi

create_user()  {

  # Return IFS back (it may be changed in file mode)
  IFS=$oldIFS

  groupadd $group

  # Sudoers
  if [ "$group" = it ] || [ "$group" = security ]
  then
    if ! grep "%$group" /etc/sudoers
    then
      cp /etc/sudoers{,.bkp}
      echo '%'"$group"' ALL=(ALL) ALL' >> /etc/sudoers
    fi
    shell=/bin/bash
  elif [ "$user" = admin ]
  then
    if ! grep "$user" /etc/sudoers
    then
      cp /etc/sudoers{,.bkp}
      echo "$user"' ALL=(ALL) ALL' >> /etc/sudoers
    fi
    shell=/bin/bash
  fi

  mkdir -v /home/$group
  useradd $user -g $group -b /home/$group -s $shell

}

# Check arguments / file / interactive mode
if [ ! -z $2 ]
then
  user=$1
  group=$2
  echo Username: $user  Group: $group
  create_user

elif [ -f $file ]
then
  oldIFS=$IFS
  IFS=$'\n'

  for line in $(cat $file)
  do
    user=$(echo $line | cut  -d' ' -f1)
    group=$(echo $line | cut -d' ' -f2)
    echo Username: $user  Group: $group
    create_user
  done

else
  echo Welcome!
  select option in "Add user" "Show users" "Exit"
  do
    case $option in
      "Add user")
        read -p "Print username: " user
        read -p "Print groupname: " group
        create_user
        ;;
      "Show users")
        cut -d: -f1 /etc/passwd
        ;;
      "Exit")
        break
        ;;
      *)
        echo Wrong option
        ;;
    esac
  done
fi
