Name: nginx-modsecurity3-centos7
Version: 3.0.3
Release: 3
Group: Applications/System
BuildArch: x86_64
Summary: modsecurity for nginx
License: GPL
Requires:          nginx
%description
Brief description of software package.
Provides: libmodsecurity.so.3 nginx-modsecurity


%prep

%build

%install
mkdir -p %{buildroot}/opt/modsecurity
cp libmodsecurity.so.3.0.3 %buildroot/opt/modsecurity
cp ngx_http_modsecurity_module.so %buildroot/opt/modsecurity
%post
echo 'load_module "/usr/lib64/nginx/modules/ngx_http_modsecurity_module.so";' > /usr/share/nginx/modules/mod-modsecurity.conf
ln -sf /opt/modsecurity/ngx_http_modsecurity_module.so /usr/lib64/nginx/modules/ngx_http_modsecurity_module.so
cat > /etc/ld.so.conf.d/modsecurity.conf << EOF
/opt/modsecurity
EOF
ldconfig
%postun
rm -f /etc/ld.so.conf.d/modsecurity.conf
rm -f /usr/lib64/nginx/modules/ngx_http_modsecurity_module.so
rm -f /usr/share/nginx/modules/mod-modsecurity.conf
ldconfig


%clean

%files
/*

%changelog
* Tue Oct 15 2019 Tom Towne <tom.towne@softchoice.com> - 3.0.3-3
- new version of nginx 

* Tue Oct 15 2019 Tom Towne <tom.towne@softchoice.com> - 3.0.3-2
- Added Requires: nginx

* Tue Oct 15 2019 Tom Towne <tom.towne@softchoice.com> - 3.0.3-1
- Initial build


