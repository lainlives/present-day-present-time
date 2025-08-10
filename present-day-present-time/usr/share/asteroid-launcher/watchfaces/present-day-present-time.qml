/*
 * Copyright (C) 2022 - Timo Könnecke <github.com/eLtMosen>
 *               2022 - Darrel Griët <dgriet@gmail.com>
 *               2022 - Ed Beroset <github.com/beroset>
 *               2016 - Sylvia van Os <iamsylvie@openmailbox.org>
 *               2015 - Florent Revest <revestflo@gmail.com>
 *               2014 - Aleksi Suomalainen <suomalainen.aleksi@gmail.com>
 * All rights reserved.
 *
 * You may use this file under the terms of BSD license as follows:
 *
 * Redistribution and use in source and binary forms, with or without
 * modification, are permitted provided that the following conditions are met:
 *     * Redistributions of source code must retain the above copyright
 *       notice, this list of conditions and the following disclaimer.
 *     * Redistributions in binary form must reproduce the above copyright
 *       notice, this list of conditions and the following disclaimer in the
 *       documentation and/or other materials provided with the distribution.
 *     * Neither the name of the author nor the
 *       names of its contributors may be used to endorse or promote products
 *       derived from this software without specific prior written permission.
 *
 * THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND
 * ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED
 * WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
 * DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDERS OR CONTRIBUTORS BE LIABLE FOR
 * ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES
 * (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
 * LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND
 * ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
 * (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
 * SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
 */

import QtQuick 2.15
import QtQuick.Shapes 1.15
import QtGraphicalEffects 1.15
import org.asteroid.controls 1.0
import org.asteroid.utils 1.0
import Nemo.Mce 1.0

Item {
    id: root

    anchors.fill: parent

    function prepareContext(ctx) {
        ctx.reset()
        ctx.fillStyle = "white"
        ctx.textAlign = "center"
        ctx.textBaseline = 'middle';
        ctx.shadowColor = "black"
        ctx.shadowOffsetX = 0
        ctx.shadowOffsetY = 0
        ctx.shadowBlur = parent.height * .0125
    }

    Item {
        id: watchfaceRoot

        anchors.centerIn: parent

        width: parent.width
        height: width

        Text {
            function generateTimeEn(time) {
                var minutesList = ["o' clock", "five<br>past", "ten<<br>past", "quarter<br>past", "twenty<", "twenty<br>five", "thirty", "thirty<br>five", "forty", "quarter<br>to", "ten<br>to", "five<br>to", "'o clock"]
                var hoursList = ["twelve", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven"]
                var minutesFirst = [false, true, true, true, false, false, false, false, false, true, true, true, false]
                var nextHour = [false, false, false, false, false, false, false, false, false, true, true, true, true]

                var minutes = Math.round(time.getMinutes() / 5)
                var hours = (time.getHours() + (nextHour[minutes] ? 1 : 0)) % 12

                var start = "<p style=\"text-align:center\">"
                var newline = "<br>"
                var end = "</p>"

                if (minutesFirst[minutes]) {
                    var generatedString = minutesList[minutes].toUpperCase() + newline + hoursList[hours].toUpperCase()
                } else {
                    var generatedString = hoursList[hours].toUpperCase() + newline + minutesList[minutes].toUpperCase()
                }

                return start + generatedString + end
            }

            id: timeDisplay

            anchors {
                verticalCenter: parent.verticalCenter
                verticalCenterOffset: -parent.height * .019
                left: parent.left
                right: parent.right
            }
            horizontalAlignment: Text.AlignHCenter
            textFormat: Text.RichText
            lineHeight: .8
            color: "white"
            font {
                pixelSize: parent.height * .15
                family: "Love LetterTW"
            }
            text: generateTimeEn(wallClock.time)
        }

        Text {
            id: dateDisplay

            anchors {
                topMargin: parent.width * .1
                top: watchfaceRoot.top
                left: parent.left
                right: parent.right
            }
            horizontalAlignment: Text.AlignHCenter
            color: "gray"
            style: Text.Outline; styleColor: "#80000000"
            opacity: .5
            font.pixelSize: parent.height * .05
            font.family: "Love LetterTW"
            //font.styleName: "Regular"
            text: wallClock.time.toLocaleString(Qt.locale(), "dddd <b>d</b> MMMM")
        }
    }





    MceBatteryLevel {
        id: batteryChargePercentage
    }

    Connections {
        target: localeManager
        function onChangesObserverChanged() {
            timeDisplay.text = Qt.binding(function() { return generateTime(wallClock.time) })
            dateDisplay.text = Qt.binding(function() { return wallClock.time.toLocaleString(Qt.locale(), "<b>ddd</b> d MMMMMMMMM") })
        }
    }

    Component.onCompleted: {
        burnInProtectionManager.widthOffset = Qt.binding(function() { return width * (nightstandMode.active ? .08 : .2)})
        burnInProtectionManager.heightOffset = Qt.binding(function() { return height * (nightstandMode.active ? .08 : .2)})
    }
}
