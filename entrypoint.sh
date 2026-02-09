#!/usr/bin/bash

# if git username is not configured, ask the user to input it
if ! git config --global user.name > /dev/null; then
  read -p "Enter your git username: " git_username
  git config --global user.name "$git_username"
fi
# and email
if ! git config --global user.email > /dev/null; then
  read -p "Enter your git email: " git_email
  git config --global user.email "$git_email"
fi

# echo username and email
echo "Git: $(git config --global user.name) ($(git config --global user.email))"

bash