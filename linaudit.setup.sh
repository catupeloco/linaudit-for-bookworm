#!/bin/bash                                                                                       
aviso (){                                                                                         
    echo ===================================
    echo $@
    echo ===================================
}
BASE=$HOME/alexiarstein
REPO=https://github.com/alexiarstein/linaudit
LOG=$BASE/$(basename $0).log
mkdir $BASE 2>/dev/null

date > $LOG
aviso Instalando el ultimo rust, ya que en Bookworm no esta el ultimo que se necesita para compilar | tee -a $LOG
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y                             | tee -a $LOG
source $HOME/.bashrc

aviso Clonando el respositorio de linaudit                                                          | tee -a $LOG
cd $BASE
rm -rf $BASE/linaudit 2>/dev/null
if ! command -v git 2>/dev/null ;  then
    aviso Instalando dependencias del script - git                                                  | tee -a $LOG
    sudo apt install git -y                                                                         | tee -a $LOG
fi
if ! command -v cc 2>/dev/null ;  then
    aviso Instalando dependencias del script - build-essential or cc                                | tee -a $LOG
    sudo apt install build-essential -y                                                             | tee -a $LOG
fi
if ! command -v unbuffer 2>/dev/null ;  then
    aviso Instalando dependencias del script - expect or unbuffer                                   | tee -a $LOG
    sudo apt install expect -y                                                                      | tee -a $LOG
fi

git clone https://github.com/alexiarstein/linaudit                                                  | tee -a $LOG
cd $BASE/linaudit/

aviso Compilando todo                                                                               | tee -a $LOG
unbuffer -p cargo build --release                                                           2>&1    | tee -a $LOG

aviso Instalando cargo-deb                                                                          | tee -a $LOG
unbuffer -p cargo install cargo-deb                                                         2>&1    | tee -a $LOG

aviso Generando deb                                                                                 | tee -a $LOG
unbuffer -p cargo deb -p linaudit                                                           2>&1    | tee -a $LOG

aviso Validando deb generado                                                                        | tee -a $LOG
dpkg --info $BASE/linaudit/target/debian/linaudit_*.deb                                             | tee -a $LOG

date >> $LOG
exit

aviso Instalando en PATH                                                                            | tee -a $LOG
sudo install -m 755 target/release/linaudit /usr/local/bin/                                         | tee -a $LOG

aviso Ejecutandolo, paciencia que demora un rato                                                    | tee -a $LOG
sleep 1
sudo linaudit
