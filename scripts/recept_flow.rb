#!/bin/env ruby
# 要graphviz `brew install graphviz`
# 事前に `gem install gviz`

# 小切手受領のフロー

require 'gviz'

Graph do
  nodes shape:"rectangle"

  #画面遷移
  add :appQRread => :appLogin, :appLogin => :appAccount
  add :appAccount => :appReceive
  add :appAccount => :appAccInit, :appAccInit => :appAccount

  #APP -> APIコール
  add :appQRread => :apiValidate
  add :appLogin => :bankAuth
  add :appAccount => :apiInfo
  add :appAccInit => :apiInit
  add :appReceive => :apiReceive

  #API -> Bankコール
  add :apiInfo => %i(bankUsers bankAccounts bankTransactions)
  add :apiReceive => :bankTransfers

  # 電話フロー
  add :telCall => :telToken, :telToken => :telAccount, :telAccount => :telTrans
  add :telToken => :apiValidate
  add :telAccount => :apiReceive



  # アプリ側画面(web)
  subgraph do
    global label:"WEB"
    nodes shape:"rectangle"

    node :appQRread, label:"QRコード読み取り"
    node :appLogin,  label:"銀行ログイン"
    node :appAccount,label:"口座情報確認"
    node :appAccInit,label:"口座情報登録"
    node :appReceive,label:"小切手受領"

    rank :same, %i(appQRread appLogin appAccount appReceive)
    rank :min, :appAccInit
  end

  # 電話
  subgraph do
    global label:"TEL"
    nodes shape:"rectangle"

    node :telCall,   label:"電話をかける"
    node :telToken,  label:"小切手番号をプッシュ"
    node :telAccount,label:"口座番号をプッシュ"
    node :telTrans,  label:"決済完了"

    rank :same, %i(telCall telToken telAccount telTrans)
  end

  # サーバ側api
  subgraph do
    global label:"API", color:"blue"
    nodes shape:"rectangle"

    node :apiInfo,   label:"ユーザー情報取得"
    node :apiInit,   label:"初期登録"
    node :apiReceive,label:"小切手受領"
    node :apiValidate, label:"小切手有効性確認"

    rank :same, :apiInfo, :apiInit, :apiReceive, :apiValidate
  end

  # 銀行api
  subgraph do
    global label:"Bank API", color:"crimson"
    nodes shape:"rectangle"

    node :bankAuth,  label:"OAuth認証"
    node :bankUsers, label:"ユーザー情報取得"
    node :bankAccounts, label:"口座情報取得"
    node :bankTransactions, label:"取引履歴取得"
    node :bankTransfers, label:"振り込み"
    rank :same, :bankAuth, :bankUsers, :bankAccounts, :bankTransactions, :bankTransfers
  end

  save "../images/receive_flow", :png
end
