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

import bb.cascades 1.4
import bb.system 1.0
import bb.cascades.places 1.0

TabbedPane {
    id: mainscreen
    
    function getInfoText() {
        return "The detected \"Snow Zone\" is based on geographic location data provided by your celluar device, and is only as accurate as that data provides. To properly determine your zone, you may need to Detect again, or confirm your address.";
    }
    
    // JS Functions.. 
    // We could do it in C++, but this is like, waaaay easier!
    
    function locationFound() {
        mainscreen.getServiceDataWithLatLng(_app.latitude, _app.longitude);
    }
    
    function populateUIWithJson(jsonString) {
        var jsonObject = JSON.parse(jsonString);
        var zone = jsonObject.zone[0];
        
        // get data
        var zoneLetterText = zone.snowZone;
        var nearAddressText = zone.nearAddress;
        var streetPriorityText = zone.streetPriority;
        var isSnowRoute = zone.isSnowRoute;
        var parkingZoneText = zone.parkingZone;
        var electoralWardText = zone.electoralWard;
        var councillorNameText = zone.councellorName;
        var councillorPhoneText = zone.councellorPhone; 
        var councillorUrlText = zone.councellorUrl;
        var garbageDayText = zone.garbageDay;
        var pickupLocationText = zone.pickupLocation;
        var wasteCalendarUrlText = zone.calendarUrl;
        var insectManagementText = zone.insectMgmtZone;
        var zoningCodeText = zone.zoningCode;
        var zoningDescriptionText = zone.zoningDescription;
        
        progress.running = false;
        
        if (zoneLetterText == null || zoneLetterText == "") {
            snowZoneLetterLabel.text = "There was a small issue. Try refreshing, or selecting from a Place.";
            snowZoneLetterLabel.textStyle.fontSize = FontSize.Small;
            snowZoneLetterLabel.textStyle.fontWeight = FontWeight.W100;

            return;
        }

        // if the zone letter is > 10 chars, this label needs to be smaller
        if (zoneLetterText.length > 10) {
            snowZoneLetterLabel.textStyle.fontSize = FontSize.Small;
            snowZoneLetterLabel.textStyle.fontWeight = FontWeight.W100;
        } else {
            snowZoneLetterLabel.textStyle.fontSize = FontSize.XXLarge;
            snowZoneLetterLabel.textStyle.fontWeight = FontWeight.W900;
        }
        
        snowZoneLetterLabel.text = zoneLetterText;
        topWardLabel.text = electoralWardText;
        nearAddressLabel.text = nearAddressText;
        initialButtonContainer.visible = false;
        
        snowZoneLetterLabel.visible = true;
/*        var textString = "" 
            + "Electoral Ward:\n  " 
            + electoralWardText
            + "\n\n"
            + "Waste Collection:\n  "
            + garbageDayText
            + "\n\n"
            + "Councillor Contact:\n  "
            + councillorNameText
            + "\n  "
            + councillorUrlText
            + "\n" 
            + councillorPhoneText
            + "\n\n"
            + "Parking Zone:\n  "
            + parkingZoneText
            + "\n\n"
            + "Insect Management Zone:\n  "
            + insectManagementText;
        jsonResultText.text = textString;
*/
    }
    
    function getData(requestUrl) {
        // show the indeterminate progress?     
        progress.running = true;   
        var request = new XMLHttpRequest();
        request.onreadystatechange = function() {
            if (request.readyState === XMLHttpRequest.DONE) {
                if (request.status === 200) {
                    // jsonResultText.text = request.responseText;
                    // this won't call.. not sure why... but lets do this in-line.
                    mainscreen.populateUIWithJson(request.responseText);
                    shareActionItem.enabled = true;
                } else {
                    
                    shareActionItem.enabled = false;
                }
            }
        }
        
        request.open("GET", requestUrl, true);
        request.send();
    }
        
    function getServiceDataWithLatLng(lat, lng) {
        var serverUrl = "http://cis.hotdang.ca/cisproxy_getter.php";
        var requestUrl = serverUrl + "?lat="
        + lat
        + "&lon="
        + lng;
        mainscreen.getData(requestUrl);
    }
    
    // controls
    Tab {
        id: mainTab
        title: "Know Your Zone"
        NavigationPane {
            Page {
                titleBar: TitleBar {
                    title: "Know Your Zone"
                }
                
                actions: [
                    ActionItem {
                        title: "Refresh Location"
                        ActionBar.placement: ActionBarPlacement.Signature
                        onTriggered: {
                            // start progress
                            progress.running = true;
                            
                            // empty text field
                            snowZoneLetterLabel.text = "";
                            topWardLabel.text = "";
                            nearAddressLabel.text = "";
                            
                            // ask the app code to get geolocation
                            _app.getPosition();
                            
                            // when connect our onDataChanged method below to when dataChanged is emitted
                            _app.dataChanged.connect(mainscreen.locationFound());
                        }
                        imageSource: "asset:///ic_refresh.png"
                    },
                    InvokeActionItem {
                        title: "Share"
                        id: shareActionItem
                        
                        imageSource: "asset:///ic_share.png"
                        query {
                            mimeType: "text/plain"
                            invokeActionId: "bb.action.SHARE"
                        }
                        onTriggered: {
                            data = "My City of Winnipeg Snow Zone is \"" + snowZoneLetterLabel.text + "\"";
                        }
                        enabled: false
                        ActionBar.placement: ActionBarPlacement.OnBar
                    },
                    ActionItem {
                        title: "Select Place"
                        ActionBar.placement: ActionBarPlacement.OnBar
                        imageSource: "asset:///icon_locate.png"
                        onTriggered: {
                            placePicker.selectPlace()
                        }
                    }
                ]
                content: 
                Container {
/*
                    ImageView {
                        horizontalAlignment: HorizontalAlignment.Fill
                        verticalAlignment: VerticalAlignment.Fill
                        imageSource: "asset:///background.png"
                    }
*/                  
                    topPadding: 32.0
                    bottomPadding: 64.0
                    leftPadding: 32.0
                    rightPadding: 32.0
                    
                    id: maincontainer
                    controls: [
                        Container {
                            horizontalAlignment: HorizontalAlignment.Center
                            verticalAlignment: VerticalAlignment.Fill
                            Label {
                                id: nearAddressLabel
                                text: "\n"
                                textStyle.fontSize: FontSize.XLarge
                                horizontalAlignment: HorizontalAlignment.Center
                            }
                            Label {
                                id: topWardLabel
                                text: ""
                                horizontalAlignment: HorizontalAlignment.Center
                                verticalAlignment: VerticalAlignment.Top
                            }
                            Label {
                                id: yourSnowZoneIsLabel
                                text: "Your Snow Zone is:"
                                textStyle.fontSize: FontSize.XXSmall
                                textStyle.fontWeight: FontWeight.Bold
                                horizontalAlignment: HorizontalAlignment.Center
                                multiline: true
                            }
                            Label {
                                id: snowZoneLetterLabel
                                textStyle.fontSize: FontSize.XXLarge
                                textStyle.fontWeight: FontWeight.W900
                                textStyle.textAlign: TextAlign.Center
                                horizontalAlignment: HorizontalAlignment.Center
                                text: ""
                                visible: true
                                multiline: true
                            }
                            ActivityIndicator {
                                id: progress
                                running: false
                                horizontalAlignment: HorizontalAlignment.Center
                                minWidth: 80.0
                                minHeight: 80.0
                            }
                            Container {
                                id: initialButtonContainer
                                horizontalAlignment: HorizontalAlignment.Fill
                                layoutProperties: StackLayoutProperties {
                                    spaceQuota: -1.0
                                }
                                layout: StackLayout {
                                    orientation: LayoutOrientation.LeftToRight
                                }
                                Button {
                                    text: "Detect by Location"
                                    onClicked: { // start progress
                                        progress.running = true; // empty text field
                                        snowZoneLetterLabel.text = "";
                                        topWardLabel.text = "";
                                        nearAddressLabel.text = "";
                                        _app.getPosition(); // when connect our onDataChanged method below to when dataChanged is emitted
                                        _app.dataChanged.connect(locationFound);
                                    }
                                }
                                Button {
                                    text: "Select from Places"
                                    onClicked: {
                                        placePicker.selectPlace();
                                    }
                                }
                            }

                        }
                    ]
                    verticalAlignment: VerticalAlignment.Fill

                    Container {
                        horizontalAlignment: HorizontalAlignment.Center
                        topPadding: 16.0
                        Button {
                            id: infoButton
                            horizontalAlignment: HorizontalAlignment.Center
                            accessibility.name: "infoButton"
                            text: "Get Info..."
                            imageSource: "asset:///ic_info.png"
                            appearance: ControlAppearance.Default
                            verticalAlignment: VerticalAlignment.Top
                            preferredWidth: 128.0
                            maxWidth: 384.0
                            attachedObjects: [
                                SystemDialog {
                                    id: infoDialog
                                    title: "About \"Know Your Zone\""
                                    body: getInfoText()
                                    cancelButton.label: ""
                                    confirmButton.label: "Got it!"
                                }
                            ]
                            onClicked: {
                                infoDialog.show()
                            }
                        }
                    }
                }
                actionBarAutoHideBehavior: ActionBarAutoHideBehavior.HideOnScroll
                actionBarVisibility: ChromeVisibility.Visible
                attachedObjects: [
                    PlacePicker {
                        id: placePicker

                        function selectPlace() {
                            var selectedPlace = show()
                            if (selectedPlace) {
                                var lat = selectedPlace.latitude;
                                var lng = selectedPlace.longitude;
                                getServiceDataWithLatLng(lat, lng);
                            } else {
                                // title.text = "no place selected"
                            }
                        }
                    }
                ]
            }
        }
    }
}