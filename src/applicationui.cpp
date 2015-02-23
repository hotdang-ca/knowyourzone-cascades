/*
 * Copyright (c) 2011-2014 BlackBerry Limited.
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 * http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

#include "applicationui.hpp"

#include <bb/cascades/Application>
#include <bb/cascades/QmlDocument>
#include <bb/cascades/AbstractPane>
#include <bb/cascades/LocaleHandler>

#include <bb/system/SystemDialog>
#include <QtLocationSubset/QGeoPositionInfoSource>
#include <QtLocationSubset/QGeoCoordinate>
#include <bb/platform/geo/GeoLocation.hpp>


using namespace bb::cascades;
using namespace bb::system;
using namespace bb::platform::geo;

ApplicationUI::ApplicationUI() :
        QObject()
{
    // prepare the localization
    m_pTranslator = new QTranslator(this);
    m_pLocaleHandler = new LocaleHandler(this);

    bool res = QObject::connect(m_pLocaleHandler, SIGNAL(systemLanguageChanged()), this, SLOT(onSystemLanguageChanged()));
    // This is only available in Debug builds
    Q_ASSERT(res);
    // Since the variable is not used in the app, this is added to avoid a
    // compiler warning
    Q_UNUSED(res);

    // initial load
    onSystemLanguageChanged();

    // Create scene document from main.qml asset, the parent is set
    // to ensure the document gets destroyed properly at shut down.
    QmlDocument *qml = QmlDocument::create("asset:///main.qml").parent(this);

    qml->setContextProperty("_app", this);
    m_latitude = 0.00;
    m_longitude = 0.00;

    // Create root object for the UI
    AbstractPane *root = qml->createRootObject<AbstractPane>();

    // Set created root object as the application scene
    Application::instance()->setScene(root);
}

void ApplicationUI::onSystemLanguageChanged()
{
    QCoreApplication::instance()->removeTranslator(m_pTranslator);
    // Initiate, load and install the application translation files.
    QString locale_string = QLocale().name();
    QString file_name = QString("KnowYourZone_%1").arg(locale_string);
    if (m_pTranslator->load(file_name, "app/native/qm")) {
        QCoreApplication::instance()->installTranslator(m_pTranslator);
    }
}

void ApplicationUI::getPosition()
{
    //Set up the position info source.
    QGeoPositionInfoSource *src = QGeoPositionInfoSource::createDefaultSource(this);

    // src->setPreferredPositioningMethods(QGeoPositionInfoSource::AllPositioningMethods);

    bool positionUpdatedConnected = connect(
            src,
            SIGNAL(positionUpdated(const QGeoPositionInfo &)),
            this,
            SLOT(positionUpdated(const QGeoPositionInfo &)));

    if (positionUpdatedConnected) {
        // Signal was successfully connected.
        // Request a single fix and wait for the
        // positionUpdated() signal to be emitted.
        src->requestUpdate(20000); // 20 seconds
    } else {
        // Failed to connect to signal.
    }

    bool updateTimeoutConnected = connect(
            src,
            SIGNAL(updateTimeout()),
            this,
            SLOT(positionUpdateTimeout()));
}

void ApplicationUI::positionUpdated (const QGeoPositionInfo & pos)
{
    // Use the position information to update your UI.
    m_latitude = pos.coordinate().latitude();
    m_longitude = pos.coordinate().longitude();
    emit dataChanged();

    // alert(tr("Position updated! \n\n Lat: %1\nLng: %2").arg(m_latitude).arg(m_longitude));
}

void ApplicationUI::positionUpdateTimeout ()
{
    // Use the position information to update your UI.
    // m_latitude = pos.coordinate().latitude();
    // m_longitude = pos.coordinate().longitude();
    // emit dataChanged();
    alert(tr("Could not locate by position. Check your Location Services Settings & Permissions."));
}

double ApplicationUI::latitude() const
{
    return m_latitude;
}

double ApplicationUI::longitude() const
{
    return m_longitude;
}

void ApplicationUI::alert(const QString &message)
{
    SystemDialog *dialog; // SystemDialog uses the BB10 native dialog.
    dialog = new SystemDialog(tr("OK"), 0); // New dialog with on 'Ok' button, no 'Cancel' button
    dialog->setTitle(tr("Alert")); // set a title for the message
    dialog->setBody(message); // set the message itself
    dialog->setDismissAutomatically(true); // Hides the dialog when a button is pressed.

    // Setup slot to mark the dialog for deletion in the next event loop after the dialog has been accepted.
    connect(dialog, SIGNAL(accepted()), dialog, SLOT(deleteLater()));
    dialog->show();
}
