#!/bin/env ruby
# 要graphviz `brew install graphviz`
# 事前に `gem install gviz`

require 'gviz'

Graph do
  nodes shape:"rectangle"

  #画面遷移
  add :appLogin => :appBalance, :appBalance => :appIssue
  add :appBalance => :appInit, :appInit => :appBalance

  #APP -> APIコール
  add :appLogin => :bankAuth
  add :appBalance => :apiCheck
  add :appInit => :apiInfo, :apiInfo => :appInit
  add :appInit => :apiInit
  add :appIssue => [:apiIssue, :apiQRcode]

  #API -> Bankコール
  add :apiInfo => %i(bankUsers bankAccounts bankTransactions)


  # アプリ側画面
  node :appLogin,  label:"ログイン"
  node :appBalance,label:"小切手残高表示"
  node :appInit,   label:"初期登録"
  node :appIssue,  label:"小切手発行"

  rank :same, :appLogin, :appBalance, :appIssue
  rank :min, :appInit

  # サーバ側api
  subgraph do
    global label:"API", color:"blue"
    nodes shape:"rectangle"

    node :apiCheck,  label:"小切手口座情報取得"
    node :apiInfo,   label:"ユーザー情報取得"
    node :apiInit,   label:"初期登録"
    node :apiIssue,  label:"小切手発行"
    node :apiQRcode, label:"QRコード生成"

    rank :same, :apiCheck, :apiInit, :apiIssue, :apiInfo
  end

  # 銀行api
  subgraph do
    global label:"Bank API", color:"crimson"
    nodes shape:"rectangle"

    node :bankAuth,  label:"OAuth認証"
    node :bankUsers, label:"ユーザー情報取得"
    node :bankAccounts, label:"口座情報取得"
    node :bankTransactions, label:"取引履歴取得"
    #node :bankTransfers, label:"<<Bank>>振り込み"
    rank :same, :bankAuth, :bankUsers, :bankAccounts, :bankTransactions
  end

  save "../images/check_flow", :png
end
