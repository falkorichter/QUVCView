QT += core gui
TARGET = QUVCView
greaterThan(QT_MAJOR_VERSION, 4): QT += widgets

CONFIG += c++11

# The following define makes your compiler emit warnings if you use
# any Qt feature that has been marked deprecated (the exact warnings
# depend on your compiler). Please consult the documentation of the
# deprecated API in order to know how to port your code away from it.
DEFINES += QT_DEPRECATED_WARNINGS

# You can also make your code fail to compile if it uses deprecated APIs.
# In order to do so, uncomment the following line.
# You can also select to disable deprecated APIs only up to a certain version of Qt.
#DEFINES += QT_DISABLE_DEPRECATED_BEFORE=0x060000    # disables all the APIs deprecated before Qt 6.0.0


SOURCES += \
    cameraview.cpp \
    fpstimer.cpp \
    main.cpp \
    mainwindow.cpp \
    uvccapture.cpp \
    uvccapturecontrols.cpp \
    uvccapturesettings.cpp \
    uvccontrolwidget.cpp \
    videowriterwidget.cpp

HEADERS += \
    cameraview.h \
    fpstimer.h \
    mainwindow.h \
    utlist.h \
    uvccapture.h \
    uvccapturecontrols.h \
    uvccapturesettings.h \
    uvccontrolwidget.h \
    videowriterwidget.h

FORMS += \
    mainwindow.ui \
    uvccapturesettings.ui \
    uvccontrolwidget.ui \
    videowriterwidget.ui

# Default rules for deployment.
qnx: target.path = /tmp/$${TARGET}/bin
else: unix:!android: target.path = /opt/$${TARGET}/bin
!isEmpty(target.path): INSTALLS += target

RESOURCES += \
    resources.qrc

macx {
    ICON = icons/QUVCView.icns
    QMAKE_INFO_PLIST = Info.plist
    CONFIG += app_bundle

    # Qt 6.7's <QtCore/qyieldcpu.h> calls __yield() on ARM without including
    # <arm_acle.h>. Newer clang/SDKs treat the implicit declaration as an
    # error, so force-include the ACLE header on Apple Silicon builds.
    contains(QMAKE_HOST.arch, arm64) {
        QMAKE_CXXFLAGS += -include arm_acle.h
    }

    # macOS SDK 14+ dropped the deprecated AGL framework, but Qt 6.7 still
    # lists -framework AGL as a GUI dependency. The app doesn't use AGL;
    # point the linker at an empty .tbd stub so the reference resolves.
    # See macos/README.md.
    QMAKE_LFLAGS += -F$$PWD/macos
}

# Locate OpenCV and libuvc through pkg-config so the build works no matter
# where Homebrew installs them (Intel /usr/local or Apple Silicon /opt/homebrew)
# and regardless of the exact library version.
QT_CONFIG -= no-pkg-config
CONFIG += link_pkgconfig
PKGCONFIG += libuvc
# OpenCV: take only the include path from pkg-config and link just the modules
# QUVCView uses. `pkg-config --libs opencv4` lists every module (dnn, gapi, ...),
# which pulls in protobuf/abseil and breaks at launch whenever Homebrew upgrades
# those without rebuilding opencv ("Library not loaded: libabsl_...").
QMAKE_CXXFLAGS += $$system(pkg-config --cflags opencv4)
LIBS += -L$$system(pkg-config --variable=libdir opencv4) -lopencv_core -lopencv_imgproc -lopencv_videoio
