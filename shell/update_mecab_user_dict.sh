#!/bin/bash

# このスクリプトは、MeCab のユーザ辞書を更新するためのスクリプトです。
# ユーザー辞書の作成・更新（USER_DIC_PATH）
# ユーザー辞書のパスをmecabの設定ファイル（DICRC_PATH）に追記

# dicrc ファイルのパスを変数に格納
DICRC_PATH="/usr/local/lib/mecab/dic/ipadic/dicrc"

# dicrc ファイルが存在するか確認
if [ ! -f "$DICRC_PATH" ]; then
  echo "Error: dicrc file does not exist at $DICRC_PATH"
  exit 1
fi

# ユーザ辞書の CSV ファイルのパスを変数に格納
USER_CSV_PATH="/var/apps/app/public/mecab/user.csv"

# ユーザ辞書の CSV ファイルが存在するか確認
if [ ! -f "$USER_CSV_PATH" ]; then
  echo "Error: user dictionary does not exist at $USER_CSV_PATH"
  exit 1
fi

# ユーザ辞書の DIV ファイルのパスを変数に格納
USER_DIC_PATH="/usr/local/lib/mecab/dic/user.dic"

# mecab-dict-index を実行して辞書の更新
sudo /usr/local/libexec/mecab/mecab-dict-index \
-d /usr/local/lib/mecab/dic/ipadic \
-u ${USER_DIC_PATH} \
-f utf-8 \
-t utf-8 \
"${USER_CSV_PATH}"

# userdic の行が存在するか確認
if grep -q "^userdic =" "$DICRC_PATH"; then
  # 既に userdic 行が存在する場合は更新
  sudo sed -i "/^userdic =.*/c\userdic = ${USER_DIC_PATH}" "$DICRC_PATH"
else
  # 新たに追加
  echo -e "\nuserdic = ${USER_DIC_PATH}" | sudo tee -a "$DICRC_PATH" > /dev/null
fi