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

TabbedPane {
    id: mainscreen
    
    // JS Functions.. 
    // We could do it in C++, but this is like, waaaay easier!
    function populateUIWithJson(jsonString) {
        var jsonObject = JSON.parse(jsonString);
        var zone = jsonObject.zone[0];
        
        snowZoneLetter.text = zone.snowZone;
        snowZoneLetter.visible = true;
        var textString = "" 
            + "Electoral Ward:\n  " 
            + zone.electoralZone
            + "\n\n"
            + "Waste Collection:\n  "
            + zone.garbageDay
            + "\n\n"
            + "Councillor Contact:\n  "
            + zone.councillor
            + "\n  "
            + zone.councillorLink
            + "\n\n"
            + "Parking Zone:\n  "
            + zone.parkingZone
            + "\n\n"
            + "Insect Management Zone:\n  "
            + zone.insectMgmt;
        jsonResultText.text = textString;
    }
    
    function getData(requestUrl) {
        // show the indeterminate progress?        
        var request = new XMLHttpRequest();
        request.onreadystatechange = function() {
            if (request.readyState === XMLHttpRequest.DONE) {
                progress.running = false;
                
                if (request.status === 200) {
                    jsonResultText.text = request.responseText;
                    // this won't call.. not sure why... but lets do this in-line.
                    mainscreen.populateUIWithJson(request.responseText);                    
                    shareActionItem.enabled = true;
                    getByLocation.enabled = true;
                } else {
                    jsonResultText.text = "Could not get location-based data. Try again.";
                    shareActionItem.enabled = false;
                    getByLocation.enabled = true;
                }
            }
        }
        
        request.open("GET", requestUrl, true);
        request.send();
    }
    
    function getServiceDataWithAddress(streetNum, streetName, streetType) {
        var serverUrl = "http://direct.hotdang.ca/comps/cis/cisproxy_getter.php";
        var requestUrl = serverUrl + "?streetNumber="
                + streetNum
                + "&streetName="
                + streetName
                + "&streetType="
                + streetType;
        mainscreen.getData(requestUrl);
    }
    
    function getServiceDataWithLatLng(lat, lng) {
        var serverUrl = "http://direct.hotdang.ca/comps/cis/cisproxy_getter.php";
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
                        title: "Refresh"
                        ActionBar.placement: ActionBarPlacement.Signature
                        onTriggered: {
                            // start progress
                            progress.running = true;
                            
                            // empty text field
                            snowZoneLetter.text = "";
                            jsonResultText.text = "";
                            
                            // hide button
                            getByLocation.enabled = false;
                            
                            // ask the app code to get geolocation
                            _app.getPosition();
                            
                            // when connect our onDataChanged method below to when dataChanged is emitted
                            _app.dataChanged.connect(getByLocation.onDataChanged);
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
                            data = "My City of Winnipeg Snow Zone is \"" + snowZoneLetter.text + "\"";
                        }
                        enabled: false
                        ActionBar.placement: ActionBarPlacement.OnBar
                    }
                ]
                content: 
                Container {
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
                                text: "Your Snow Zone is:"
                                textStyle.fontSize: FontSize.XLarge
                                textStyle.fontWeight: FontWeight.Bold
                                horizontalAlignment: HorizontalAlignment.Center
                            }
                            
                            Button {
                                id: getByLocation
                                objectName: getByLocation
                                text: "Get with Current Location"
                                horizontalAlignment: HorizontalAlignment.Center
                                onClicked: {
                                    // start progress
                                    progress.running = true;
                                    
                                    // empty text field
                                    snowZoneLetter.text = "";
                                    jsonResultText.text = "";
                                    
                                    // hide button
                                    getByLocation.enabled = false;
                                    
                                    // ask the app code to get geolocation
                                    _app.getPosition();
                                    
                                    // when connect our onDataChanged method below to when dataChanged is emitted
                                    _app.dataChanged.connect(getByLocation.onDataChanged);  
                                }
                                function onDataChanged() {
                                    getByLocation.text = "Detect Again...";
                                    mainscreen.getServiceDataWithLatLng(_app.latitude, _app.longitude);
                                }
                            }
                            ActivityIndicator {
                                id: progress
                                running: false
                                horizontalAlignment: HorizontalAlignment.Center
                                minWidth: 80.0
                                minHeight: 80.0
                            }
                            Label {
                                id: snowZoneLetter
                                textStyle.fontSize: FontSize.XXLarge
                                textStyle.fontWeight: FontWeight.Bold
                                textStyle.textAlign: TextAlign.Center
                                horizontalAlignment: HorizontalAlignment.Center
                                textStyle.fontFamily: "Arial Black"
                                text: ""
                                visible: false
                            
                            }
                        },
                        Container {
                            ScrollView {
                                horizontalAlignment: HorizontalAlignment.Center
                                verticalAlignment: VerticalAlignment.Fill
                                Container {
                                    TextArea {
                                        id: jsonResultText
                                        hintText: "Result will show up here..."
                                        editable: false
                                    }
                                    Container {
                                        layout: StackLayout {
                                            orientation: LayoutOrientation.LeftToRight
                                        }
                                        verticalAlignment: VerticalAlignment.Bottom
                                        
                                        Label {
                                            textStyle.fontSize: FontSize.XXSmall
                                            text: "The detected \"Snow Zone\" is based on geographic location data provided by your celluar device, and is only as accurate as that data provides. To properly determine your zone, you may need to Detect again, or confirm your address."
                                            multiline: true
                                            verticalAlignment: VerticalAlignment.Center
                                        }
                                        ImageView {
                                            imageSource: "asset:///loader@3x.png"
                                            scalingMethod: ScalingMethod.AspectFit
                                            verticalAlignment: VerticalAlignment.Center
                                            maxWidth: 768.0
                                            maxHeight: 768.0
                                            horizontalAlignment: HorizontalAlignment.Right
                                            minWidth: 128.0
                                            minHeight: 128.0
                                        
                                        }
                                    }
                                }                                
                            }
                        } 
                    ]
                    verticalAlignment: VerticalAlignment.Fill

                }
                actionBarAutoHideBehavior: ActionBarAutoHideBehavior.HideOnScroll
                actionBarVisibility: ChromeVisibility.Visible
            }
        }
    }
}