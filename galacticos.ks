lang en_US.UTF-8
keyboard us
timezone UTC
selinux --enforcing
services --enabled=NetworkManager,sddm,earlyoom
network --bootproto=dhcp --device=link --activate
rootpw --lock
user --name=galactic --groups=wheel --password=galactic --plaintext
bootloader --append="quiet splash loglevel=0 rd.systemd.show_status=false"
zerombr
clearpart --all --initlabel
part / --size=6144 --fstype=ext4
url --mirrorlist=https://fedoraproject.org
repo --name=updates --mirrorlist=https://fedoraproject.org

%packages --excludedocs --nocore
@standard
kernel
grub2-pc
grub2-pc-modules
grub2-efi-x64
grub2-efi-x64-modules
shim-x64
efibootmgr
syslinux
dracut-live
livesys-scripts
plymouth
plymouth-plugin-script
librsvg2-tools
zram-generator
earlyoom
calamares
calamares-libs
plasma-desktop
plasma-workspace
plasma-workspace-wayland
sddm
sddm-breeze
kwin
konsole
dolphin
kate
plasma-nm
plasma-pa
kde-gtk-config
breeze-gtk
kvantum
xdg-desktop-portal-kde
python3-pyqt6
plasma-discover
plasma-discover-flatpak
flatpak
distrobox
podman
git
curl
jetbrains-mono-fonts-all
google-noto-sans-fonts
-akonadi*
-kdepim*
%end

%post --erroronfail
mkdir -p /usr/share/pixmaps /usr/share/plymouth/themes/galactic /usr/share/galacticos/art
mkdir -p /etc/calamares/branding/galactic /etc/calamares/modules /etc/skel/Desktop
mkdir -p /etc/systemd/zram-generator.conf.d /etc/skel/.config/Kvantum /etc/sddm.conf.d
mkdir -p /usr/share/plasma/plasmoids/org.galacticos.menu/contents/ui
mkdir -p /usr/share/plasma/layout-templates/org.galacticos.desktop/contents

printf '<svg xmlns="http://w3.org" width="256" height="256" viewBox="0 0 256 256"><defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#e0aaff"/><stop offset="0.5" stop-color="#3a86ff"/><stop offset="1" stop-color="#00f5d4"/></linearGradient></defs><path d="M176 84C163 68 145 60 124 60 84 60 56 89 56 128s28 68 69 68c36 0 63-22 68-58v-16h-67v24h37c-5 16-19 25-38 25-26 0-42-18-42-43s16-43 42-43c14 0 25 5 33 15z" fill="url(#g)"/><path d="M236 96c4 22-40 54-102 70S34 176 30 156" fill="none" stroke="url(#g)" stroke-width="9" stroke-linecap="round"/><path d="M188 46l4 13 13 4-13 4-4 13-4-13-13-4 13-4z" fill="#fff"/></svg>' > /usr/share/pixmaps/galacticos-logo.svg
rsvg-convert -w 128 -h 128 /usr/share/pixmaps/galacticos-logo.svg -o /usr/share/plymouth/themes/galactic/logo.png

printf '<svg xmlns="http://w3.org" width="320" height="150"><rect width="320" height="150" fill="#180d2e"/><ellipse cx="160" cy="75" rx="130" ry="45" fill="#ff758f" opacity="0.6"/></svg>' > /usr/share/galacticos/art/morning.svg
printf '<svg xmlns="http://w3.org" width="320" height="150"><rect width="320" height="150" fill="#0b1836"/><ellipse cx="160" cy="75" rx="130" ry="45" fill="#00f5d4" opacity="0.6"/></svg>' > /usr/share/galacticos/art/afternoon.svg
printf '<svg xmlns="http://w3.org" width="320" height="150"><rect width="320" height="150" fill="#070514"/><ellipse cx="160" cy="75" rx="130" ry="45" fill="#9d4edd" opacity="0.6"/></svg>' > /usr/share/galacticos/art/night.svg

printf 'NAME=GalacticOS\nVERSION=1.0\nID=galacticos\nID_LIKE=fedora\nPRETTY_NAME="GalacticOS 1.0 (Nebula)"\nLOGO=galacticos-logo\n' > /etc/os-release
echo galacticos > /etc/hostname

printf '[Plymouth Theme]\nName=GalacticOS\nModuleName=script\n[script]\nImageDir=/usr/share/plymouth/themes/galactic\nScriptFile=/usr/share/plymouth/themes/galactic/g.script\n' > /usr/share/plymouth/themes/galactic/galactic.plymouth
printf 'Window.SetBackgroundTopColor(0.02,0.015,0.05);Window.SetBackgroundBottomColor(0.05,0.04,0.12);l=Image("logo.png");s=Sprite(l);s.SetX(Window.GetWidth()/2-64);s.SetY(Window.GetHeight()/2-110);t=Image.Text("G A L A C T I C  O S",0.9,0.95,1,1,"JetBrains Mono Bold 18");ts=Sprite(t);ts.SetX(Window.GetWidth()/2-t.GetWidth()/2);ts.SetY(Window.GetHeight()/2+30);' > /usr/share/plymouth/themes/galactic/g.script
plymouth-set-default-theme -R galactic || true

printf '[zram0]\nzram-size = ram\ncompression-algorithm = zstd\n' > /etc/systemd/zram-generator.conf.d/00-galactic.conf
printf 'vm.swappiness=150\nvm.vfs_cache_pressure=50\n' > /etc/sysctl.d/99-galactic.conf
flatpak remote-add --if-not-exists flathub https://flathub.org || true

printf '#!/usr/bin/env bash\nset -e\ndistrobox list|grep -q aur||distrobox create --name aur --image archlinux:latest --yes\ndistrobox enter aur -- bash -c "command -v yay||(sudo pacman -Syu --noconfirm base-devel git&&git clone https://archlinux.org /tmp/y&&cd /tmp/y&&makepkg -si --noconfirm);yay -S --noconfirm $@"\n' > /usr/local/bin/aur && chmod +x /usr/local/bin/aur

printf '#!/usr/bin/env python3\nimport sys,subprocess\nfrom PyQt6.QtWidgets import *\napp=QApplication(sys.argv);w=QWidget();w.setWindowTitle("Galactic Control Center");w.setStyleSheet("background:#0b091a;color:#fff;font-size:14px");l=QVBoxLayout(w)\nb1=QPushButton("Open Visual App Store (Flatpak)");b1.clicked.connect(lambda:subprocess.Popen(["plasma-discover"]));l.addWidget(b1)\nb2=QPushButton("Edit Taskbar Layout Visually");b2.clicked.connect(lambda:subprocess.Popen(["qdbus6","org.kde.plasmashell","/PlasmaShell","evaluateScript","panelIds.forEach(i=>panelById(i).editMode=true)"]));l.addWidget(b2)\nb3=QPushButton("Toggle Max FPS Mode (Disable Blur)");b3.clicked.connect(lambda:(subprocess.run(["kwriteconfig6","--file","kwinrc","--group","Plugins","--key","blurEnabled","false"]),subprocess.Popen(["qdbus6","org.kde.KWin","/KWin","reconfigure"])));l.addWidget(b3)\nw.resize(420,240);w.show();sys.exit(app.exec())\n' > /usr/local/bin/galactic-studio && chmod +x /usr/local/bin/galactic-studio
printf '[Desktop Entry]\nType=Application\nName=Galactic Control Center\nExec=galactic-studio\nIcon=/usr/share/pixmaps/galacticos-logo.svg\nCategories=Settings;\n' > /usr/share/applications/galactic-studio.desktop

printf '{"KPlugin":{"Icon":"/usr/share/pixmaps/galacticos-logo.svg","Id":"org.galacticos.menu","Name":"Galactic Menu"},"X-Plasma-API-Minimum-Version":"6.0"}\n' > /usr/share/plasma/plasmoids/org.galacticos.menu/metadata.json
printf 'import QtQuick\nimport QtQuick.Layouts\nimport org.kde.plasma.plasmoid\nimport org.kde.plasma.private.kicker as Kicker\nimport org.kde.kirigami as Kirigami\nimport org.kde.coreaddons as KCoreAddons\nPlasmoidItem{id:r;preferredRepresentation:compactRepresentation;KCoreAddons.KUser{id:u}Kicker.ProcessRunner{id:p}property int h:new Date().getHours();property string g:h>=5&&h<12?"Good morning, ":h<18?"Good afternoon, ":"Good evening, ";property string a:h>=5&&h<12?"file:///usr/share/galacticos/art/morning.svg":h<18?"file:///usr/share/galacticos/art/afternoon.svg":"file:///usr/share/galacticos/art/night.svg";compactRepresentation:MouseArea{implicitWidth:36;implicitHeight:36;onClicked:r.expanded=!r.expanded;Kirigami.Icon{anchors.centerIn:parent;width:28;height:28;source:"/usr/share/pixmaps/galacticos-logo.svg"}}fullRepresentation:Rectangle{implicitWidth:680;implicitHeight:380;color:"#e60c0a1d";radius:18;border.width:1.5;border.color:"#4cc9f0";RowLayout{anchors.fill:parent;anchors.margins:16;spacing:14;ColumnLayout{Layout.preferredWidth:150;spacing:8;Text{text:"Galactic OS";color:"#fff";font.bold:true;font.pixelSize:16}Repeater{model:[{l:"Customize OS",c:"galactic-studio"},{l:"App Store",c:"plasma-discover"},{l:"Files",c:"dolphin"},{l:"Settings",c:"systemsettings"},{l:"Install OS",c:"pkexec calamares"}];delegate:MouseArea{Layout.fillWidth:true;height:32;onClicked:{p.runMenuId(modelData.c);r.expanded=false}Text{text:modelData.l;color:"#e2e8f0";font.pixelSize:13}}}Item{Layout.fillHeight:true}}ColumnLayout{Layout.fillWidth:true;spacing:10;Rectangle{Layout.fillWidth:true;height:34;radius:17;color:"#263a86ff";Text{anchors.centerIn:parent;text:"Search apps & files...";color:"#cbd5e1"}MouseArea{anchors.fill:parent;onClicked:{p.runMenuId("qdbus6 org.kde.krunner /App display");r.expanded=false}}}Image{Layout.fillWidth:true;height:120;source:r.a;fillMode:Image.PreserveAspectCrop}Text{text:r.g+(u.loginName||"galactic")+"!";color:"#fff";font.bold:true;font.pixelSize:15}Item{Layout.fillHeight:true}}}}}\n' > /usr/share/plasma/plasmoids/org.galacticos.menu/contents/ui/main.qml

printf 'modules-search: [ local ]\nsequence:\n- show: [ welcome, locale, keyboard, partition, users, summary ]\n- exec: [ partition, mount, unpackfs, machineid, fstab, locale, keyboard, localecfg, users, displaymanager, networkcfg, hwclock, services-systemd, bootloader, umount ]\n- show: [ finished ]\nbranding: galactic\nprompt-install: true\n' > /etc/calamares/settings.conf
printf 'efiBootLoader: "grub"\nkernelSearchPath: "/boot"\nkernelPattern: "^vmlinuz.*"\ngrubInstall: "grub2-install"\ngrubMkconfig: "grub2-mkconfig"\ngrubCfg: "/boot/grub2/grub.cfg"\ngrubProbe: "grub2-probe"\nefiBootMgr: "efibootmgr"\ninstallEFIFallback: true\n' > /etc/calamares/modules/bootloader.conf
printf 'componentName: galactic\nstrings:\n productName: "GalacticOS"\n shortProductName: "GalacticOS"\n version: "1.0"\n shortVersion: "1.0"\n versionedName: "GalacticOS 1.0"\n shortVersionedName: "GalacticOS 1.0"\n bootloaderEntryName: "GalacticOS"\nimages:\n productLogo: "/usr/share/pixmaps/galacticos-logo.svg"\n productIcon: "/usr/share/pixmaps/galacticos-logo.svg"\n' > /etc/calamares/branding/galactic/branding.desc
printf '[Desktop Entry]\nType=Application\nName=Install GalacticOS\nExec=pkexec calamares\nIcon=/usr/share/pixmaps/galacticos-logo.svg\nCategories=System;\n' > /etc/skel/Desktop/install.desktop && chmod +x /etc/skel/Desktop/install.desktop

git clone --depth=1 https://github.com /tmp/S && cp -r /tmp/S/kde/plasma/desktoptheme/* /usr/share/plasma/desktoptheme/ && cp -r /tmp/S/kde/colorschemes/* /usr/share/color-schemes/ && cp -r /tmp/S/kde/kvantum/* /usr/share/Kvantum/ && rm -rf /tmp/S
git clone --depth=1 gitlab.com /tmp/B && cp -r /tmp/B /usr/share/icons/BeautyLine && rm -rf /tmp/B
printf '[Basic Settings]\nIndexing-Enabled=false\n' > /etc/skel/.config/baloofilerc
printf '[General]\nColorScheme=Sweet\nName=Sweet\n[Icons]\nTheme=BeautyLine\n[KDE]\nAnimationDurationFactor=0.45\nLookAndFeelPackage=Sweet\nwidgetStyle=kvantum\n' > /etc/skel/.config/kdeglobals
printf '[General]\ntheme=Sweet-transparent\n' > /etc/skel/.config/Kvantum/kvantum.kvconfig
printf '[Compositing]\nAnimationSpeed=2\nGLCore=true\nLatencyPolicy=Low\n[Effect-blur]\nBlurStrength=5\n[Plugins]\nblurEnabled=true\ncontrastEnabled=true\nkwin4_effect_translucencyEnabled=true\n' > /etc/skel/.config/kwinrc
printf '{"KPlugin":{"Id":"org.galacticos.desktop","Name":"GalacticOS"}}\n' > /usr/share/plasma/layout-templates/org.galacticos.desktop/metadata.json
printf 'var b=new Panel;b.location="bottom";b.height=46;b.floating=true;b.addWidget("org.galacticos.menu");b.addWidget("org.kde.plasma.panelspacer");var t=b.addWidget("org.kde.plasma.icontasks");t.currentConfigGroup=Array("General");t.writeConfig("launchers","applications:galactic-studio.desktop,applications:org.kde.discover.desktop,applications:org.kde.dolphin.desktop,applications:systemsettings.desktop");b.addWidget("org.kde.plasma.panelspacer");b.addWidget("org.kde.plasma.systemtray");b.addWidget("org.kde.plasma.digitalclock");\n' > /usr/share/plasma/layout-templates/org.galacticos.desktop/contents/layout.js
printf '[Autologin]\nUser=galactic\nSession=plasma\n' > /etc/sddm.conf.d/autologin.conf
%end
