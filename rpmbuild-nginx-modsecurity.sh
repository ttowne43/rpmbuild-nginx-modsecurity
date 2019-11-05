#/bin/bash
RED='\033[0;31m'
GRN='\033[0;32m'
NC='\033[0m' # No Color
WORKING_DIR=`pwd`

#From https://github.com/SpiderLabs/ModSecurity/wiki/Compilation-recipes-for-v3.x#centos-7-rpm

#Install needed packages:
#yum -y install epel-release
#yum -y install nginx
#yumdownloader --source nginx
#yum install -y git rpm-build gperftools-devel openssl-devel pcre-devel zlib-devel \
#GeoIP-devel gd-devel perl-devel libxslt-devel perl-ExtUtils-Embed.noarch gcc gcc-c++ 
cd ~
#clean all
echo -e ${GRN}Clean the last install${NC}
rm -rf nginx/
rm -rf ModSecurity-nginx
rm -rf ModSecurity
rm -f rpmbuild/BUILD/libmodsecurity.so.3.*
rm -f rpmbuild/BUILD/ngx_http_modsecurity_module.so
rm -f nginx-1.1*.src.rpm
rm -fr nginx-1.1*
#yumdownloader --source nginx
echo -e ${GRN}Download the src rpm${NC}
yumdownloader --source nginx --disablerepo=google-cloud-sdk
rpm -i nginx-1.1*.src.rpm

#libModSecurity
#yum install -y git rpm-build gperftools-devel openssl-devel pcre-devel zlib-devel \
#GeoIP-devel gd-devel perl-devel libxslt-devel perl-ExtUtils-Embed.noarch gcc gcc-c++ autoconf automake libtool
# Clone modsecurity repository & compile modsecurity connector
echo -e ${GRN}Git compile and install libModSecurity${NC}

git clone --depth 1 -b v3/master --single-branch https://github.com/SpiderLabs/ModSecurity
cd ModSecurity
git submodule init
git submodule update
./build.sh
./configure
make -j2
#takes about 15 minutes
make install

#nginx connector
#cd /root
echo -e ${GRN}Git compile and install the nginx connector module${NC}
cd ~/
mkdir nginx
git clone --depth 1 https://github.com/SpiderLabs/ModSecurity-nginx.git
#unpack correct version from rpm package
#tar zxf /root/rpmbuild/SOURCES/nginx-1.12.2.tar.gz
#cd nginx-1.12.2/
tar zxf ~/rpmbuild/SOURCES/nginx-1.*.tar.gz
cd nginx-1.*
#generate build string
#nginx -V 2>&1 | grep 'configure arguments' | sed "s#configure arguments:#./configure --add-dynamic-module=../ModSecurity-nginx #g" 
# if looks good, compile

nginx -V 2>&1 | grep 'configure arguments' | sed "s#configure arguments:#./configure --add-dynamic-module=../ModSecurity-nginx #g" |bash
make modules
#cd /root
#mkdir -p /root/rpmbuild/BUILD
echo -e ${GRN}Copy the raw module files to rpmbuild/BUILD${NC}
cd ~/
mkdir -p ~/rpmbuild/BUILD
find . -type f -iname 'libmodsecurity.so.3.*' -exec cp {} ~/rpmbuild/BUILD \;
find . -type f -iname 'ngx_http_modsecurity_module.so' -exec cp {} ~/rpmbuild/BUILD \;

#Build RPM package
#rpm spec file  nginx-modsecurity.spec
#cd /root/rpmbuild/SPECS
echo -e ${GRN}Copy the spec file and build the rpm${NC}
cp $WORKING_DIR/nginx-modsecurity.spec ~/rpmbuild/SPECS
cd ~/rpmbuild/SPECS
#create file
#nginx-modsecurity.spec
rpmbuild -ba nginx-modsecurity.spec
echo -e ${GRN}Copy the rpm artifact to 172.20.1.241 repo${NC}
scp ~/rpmbuild/RPMS/x86_64/nginx-modsecurity3-centos7-3.0.3-*.x86_64.rpm scadmin@172.20.1.241:/usr/share/nginx/html/repos/centos/7/softchoice/Packages/
echo -e ${GRN}Finished${NC}
