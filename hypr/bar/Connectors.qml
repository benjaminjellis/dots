import QtQuick

Canvas {
    property int count: 0
    Behavior on count { NumberAnimation { duration: 440; easing.type: Easing.OutCubic } }
    onCountChanged: requestPaint()
    onPaint: {
        const c = getContext("2d")
        c.reset()
        const amber="#f08724"
        c.font="bold 11px monospace"
        for (let bank=0;bank<6;bank++) {
            const x=[0,92,179,239,330,417][bank]
            const slope=[1,-1,-1,1,-1,-1][bank]*14
            for(let row=0;row<8;row++) {
                const y=19+row*32
                const top=y-slope/2
                c.beginPath()
                c.moveTo(x,top)
                c.lineTo(x+52,top+slope)
                c.lineTo(x+52,top+slope+17)
                c.lineTo(x,top+17)
                c.closePath()
                c.fillStyle=bank*8+row<count ? "#5ee39b" : "#4a0700"
                c.fill()
                c.fillStyle=amber
                c.fillRect(x-1,top-2,8,7)
                if (bank===1 || bank===2 || bank===5) {
                    const code=["","E","F","","","K"][bank]
                    c.fillText(code+(13+row+bank*8),x-26,top+3)
                    c.fillRect(x-38,top+8,38,1)
                }
            }
        }
        c.fillStyle="#e31c18"
        c.fillRect(148,0,3,height)
        c.fillStyle=amber
        c.fillRect(153,0,1,height)
        c.fillRect(391,0,1,height)
    }
}
