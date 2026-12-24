Name:           blackbird-launcher
Version:        0.2.0
Release:        1%{?dist}
Summary:        Search-first application launcher for KDE Plasma 6

License:        GPL-3.0-or-later
URL:            https://github.com/Kasull-454/BlackBird-Launcher
Source0:        %{url}/archive/v%{version}/BlackBird-Launcher-%{version}.tar.gz

BuildRequires:  cmake
BuildRequires:  extra-cmake-modules
BuildRequires:  gcc-c++
BuildRequires:  kf6-rpm-macros
BuildRequires:  cmake(Qt6Gui)
BuildRequires:  cmake(Qt6Qml)
BuildRequires:  cmake(KF6WindowSystem)

Requires:       plasma-workspace
Requires:       plasma-milou
Requires:       kf6-kwindowsystem%{?_isa}

%description
A search-first application launcher for KDE Plasma 6, with favorites, folders,
custom quick actions, commands in the search field and a translucent, blurred
background. The blur comes from a small QML plugin; the rest is QML.

%prep
%autosetup -n BlackBird-Launcher-%{version}

%build
%cmake_kf6
%cmake_build

%install
%cmake_install

%files
%license LICENSE
%doc README.md
%{_kf6_datadir}/plasma/plasmoids/org.moissanite.blackbird.launcher/
%{_kf6_qmldir}/org/moissanite/blackbird/private/

%changelog
* Fri Dec 25 2026 Omar Cavaleri - 0.2.0-1
- Blur behind the translucent background, through a QML plugin
