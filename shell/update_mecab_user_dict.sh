#!/bin/bash

# This script updates the MeCab user dictionary.
# Create/update user dictionary (USER_DIC_PATH)
# Append user dictionary path to MeCab configuration file (DICRC_PATH)

# Store dicrc file path in variable
DICRC_PATH="/usr/local/lib/mecab/dic/ipadic/dicrc"

# Check if dicrc file exists
if [ ! -f "$DICRC_PATH" ]; then
  echo "Error: dicrc file does not exist at $DICRC_PATH"
  exit 1
fi

# Store user dictionary CSV file path in variable
USER_CSV_PATH="/var/apps/app/public/mecab/user.csv"

# Check if user dictionary CSV file exists
if [ ! -f "$USER_CSV_PATH" ]; then
  echo "Error: user dictionary does not exist at $USER_CSV_PATH"
  exit 1
fi

# Store user dictionary DIC file path in variable
USER_DIC_PATH="/usr/local/lib/mecab/dic/user.dic"

# Run mecab-dict-index to update dictionary
sudo /usr/local/libexec/mecab/mecab-dict-index \
-d /usr/local/lib/mecab/dic/ipadic \
-u ${USER_DIC_PATH} \
-f utf-8 \
-t utf-8 \
"${USER_CSV_PATH}"

# Check if userdic line exists
if grep -q "^userdic =" "$DICRC_PATH"; then
  # Update if userdic line already exists
  sudo sed -i "/^userdic =.*/c\userdic = ${USER_DIC_PATH}" "$DICRC_PATH"
else
  # Add new line
  echo -e "\nuserdic = ${USER_DIC_PATH}" | sudo tee -a "$DICRC_PATH" > /dev/null
fi