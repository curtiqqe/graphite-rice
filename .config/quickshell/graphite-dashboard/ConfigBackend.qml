import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: backend

    property string statusText: "Ready"
    property string lastBindWrite: ""
    property var settings: ({
        rounding: 14,
        gaps_in: 4,
        gaps_out: 8,
        blur: true,
        shadow: true,
        blur_size: 6,
        blur_passes: 2,
        animation_speed: 5,
        active_opacity: 1.0,
        inactive_opacity: 0.96
    })

    signal settingsSaved()
    signal settingsLoaded()
    signal bindsLoaded(var rows)

    function shQuote(value) {
        return "'" + String(value).replace(/'/g, "'\\''") + "'"
    }

    function loadSettings() {
        settingsLoader.running = true
    }

    function persistSettings(values) {
        const json = JSON.stringify(values).replace(/'/g, "'\\''")
        settingsWriter.command = ["bash", "-lc",
            "python3 -c " + shQuote(
                "import json, os\n" +
                "d=json.loads('" + json + "')\n" +
                "p=os.path.expanduser('~/.config/hypr/hyprland/tuning.lua')\n" +
                "out=['-- Runtime-tunable values edited by Graphite Command Center.', '-- Kept separate from the hand-written modules so UI changes never rewrite', '-- the structure or comments of the main configuration.', 'return {']\n" +
                "order=['rounding','gaps_in','gaps_out','shadow','blur','blur_size','blur_passes','animation_speed','active_opacity','inactive_opacity']\n" +
                "for k in order:\n" +
                " v=d[k]\n" +
                " if isinstance(v,bool): s='true' if v else 'false'\n" +
                " elif isinstance(v,float): s=format(v,'.2f')\n" +
                " else: s=str(int(v))\n" +
                " out.append('    %s = %s,' % (k,s))\n" +
                "out.append('}')\n" +
                "open(p,'w').write('\\n'.join(out)+'\\n')\n" +
                "print('saved')"
            )
        ]
        settingsWriter.running = true
    }

    function applySettings(values) {
        const v = {
            rounding: parseInt(values.rounding),
            gaps_in: parseInt(values.gaps_in),
            gaps_out: parseInt(values.gaps_out),
            blur: !!values.blur,
            shadow: !!values.shadow,
            blur_size: parseInt(values.blur_size),
            blur_passes: parseInt(values.blur_passes),
            animation_speed: parseInt(values.animation_speed),
            active_opacity: parseFloat(values.active_opacity),
            inactive_opacity: parseFloat(values.inactive_opacity)
        }
        const shadow = v.shadow ? "true" : "false"
        const blur = v.blur ? "true" : "false"
        const lua = 'hl.config({ decoration = { rounding = ' + v.rounding
            + ', active_opacity = ' + v.active_opacity.toFixed(2)
            + ', inactive_opacity = ' + v.inactive_opacity.toFixed(2)
            + ', blur = { enabled = ' + blur + ', size = ' + v.blur_size + ', passes = ' + v.blur_passes + ' }, shadow = { enabled = ' + shadow + ' } } }); '
            + 'hl.config({ general = { gaps_in = ' + v.gaps_in + ', gaps_out = ' + v.gaps_out + ' } }); '
            + 'hl.animation({ leaf = "windowsIn", enabled = true, speed = ' + v.animation_speed + ', bezier = "silverOut", style = "popin 90%" }); '
            + 'hl.animation({ leaf = "windowsOut", enabled = true, speed = ' + Math.max(1, v.animation_speed - 1) + ', bezier = "silverIn", style = "popin 94%" }); '
            + 'hl.animation({ leaf = "windowsMove", enabled = true, speed = ' + v.animation_speed + ', bezier = "silverMove", style = "slide" }); '
            + 'hl.animation({ leaf = "workspaces", enabled = true, speed = ' + v.animation_speed + ', bezier = "silverMove", style = "slidefade 15%" }); '
            + 'hl.animation({ leaf = "specialWorkspace", enabled = true, speed = ' + v.animation_speed + ', bezier = "silverMove", style = "slidefadevert 15%" }); '
            + 'return "applied"'
        applyRunner.command = ["hyprctl", "repl", lua]
        applyRunner.running = true
    }

    function saveSettings(values) {
        settings = values
        persistSettings(values)
    }

    function loadBinds() {
        bindsReader.running = true
    }

    function replaceBind(oldKeys, newKeys, command, label, optionsText) {
        const payload = JSON.stringify({
            oldKeys: oldKeys,
            newKeys: newKeys,
            command: command,
            label: label,
            options: optionsText
        }).replace(/'/g, "'\\''")
        bindsWriter.command = ["bash", "-lc",
            "python3 -c " + shQuote(
                "import json,re\n" +
                "d=json.loads('" + payload + "')\n" +
                "p=os.path.expanduser('~/.config/hypr/hyprland/custom-binds.lua')\n" +
                "text=open(p).read()\n" +
                "m=re.search(r'-- BEGIN GRAPHITE CUSTOM BINDS\\n(.*?)-- END GRAPHITE CUSTOM BINDS',text,re.S)\n" +
                "rows=[]\n" +
                "if m and m.group(1).strip():\n" +
                " for line in m.group(1).splitlines():\n" +
                "  z=re.search(r'keys\s*=\s*(\".*?\"),\s*command\s*=\s*(\".*?\"),\s*label\s*=\s*(\".*?\")',line,re.S)\n" +
                "  if z: rows.append({'keys':json.loads(z.group(1)),'command':json.loads(z.group(2)),'label':json.loads(z.group(3))})\n" +
                "rows=[r for r in rows if r['keys'].lower()!=d['oldKeys'].lower()]\n" +
                "if d['newKeys'] and d['command']:\n" +
                " rows.append({'keys':d['newKeys'],'command':d['command'],'label':d['label']})\n" +
                "block=''.join('    { keys = %s, command = %s, label = %s },\\n' % (json.dumps(r['keys'],ensure_ascii=False),json.dumps(r['command'],ensure_ascii=False),json.dumps(r['label'],ensure_ascii=False)) for r in rows)\n" +
                "text=text[:m.start(1)]+block+text[m.end(1):]\n" +
                "open(p,'w').write(text)\n" +
                "print('saved')"
            )
        ]
        bindsWriter.running = true
    }

    Process {
        id: settingsLoader
        command: ["bash", "-lc", "python3 -c " + shQuote(
            "import re,json\n" +
            "s=open(os.path.expanduser('~/.config/hypr/hyprland/tuning.lua')).read()\n" +
            "d={}\n" +
            "for key,val in re.findall(r'^\\s*(\\w+)\\s*=\\s*([^,]+),',s,re.M):\n" +
            " val=val.strip()\n" +
            " d[key]={'true':True,'false':False}.get(val, val)\n" +
            "print(json.dumps(d))"
        )]
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: {
                try {
                    const parsed = JSON.parse(text)
                    const normalized = {}
                    const intKeys = ["rounding", "gaps_in", "gaps_out", "blur_size", "blur_passes", "animation_speed"]
                    const floatKeys = ["active_opacity", "inactive_opacity"]
                    for (const key in parsed) {
                        if (intKeys.indexOf(key) !== -1)
                            normalized[key] = parseInt(parsed[key])
                        else if (floatKeys.indexOf(key) !== -1)
                            normalized[key] = parseFloat(parsed[key])
                        else
                            normalized[key] = parsed[key] === true || parsed[key] === "true"
                    }
                    backend.settings = Object.assign({}, backend.settings, normalized)
                    backend.settingsLoaded()
                } catch (error) {}
            }
        }
    }

    Process {
        id: settingsWriter
        running: false
        stdout: StdioCollector { waitForEnd: true; onStreamFinished: backend.statusText = text.trim() || "Saved" }
        stderr: StdioCollector { waitForEnd: true; onStreamFinished: backend.statusText = text.trim() || backend.statusText }
        onExited: {
            if (exitCode === 0) {
                backend.applySettings(backend.settings)
                backend.settingsSaved()
            }
        }
    }

    Process {
        id: applyRunner
        stdout: StdioCollector { waitForEnd: true; onStreamFinished: backend.statusText = text.trim() === "applied" ? "Applied" : text.trim() }
        stderr: StdioCollector { waitForEnd: true; onStreamFinished: backend.statusText = text.trim() }
    }

    Process {
        id: bindsReader
        command: ["bash", "-lc", "python3 -c " + shQuote(
            "import re,json\n" +
            "s=open(os.path.expanduser('~/.config/hypr/hyprland/custom-binds.lua')).read()\n" +
            "m=re.search(r'-- BEGIN GRAPHITE CUSTOM BINDS\\n(.*?)-- END GRAPHITE CUSTOM BINDS',s,re.S)\n" +
            "rows=[]\n" +
            "if m and m.group(1).strip():\n" +
            " for line in m.group(1).splitlines():\n" +
            "  z=re.search(r'keys\s*=\s*(\".*?\"),\s*command\s*=\s*(\".*?\"),\s*label\s*=\s*(\".*?\")',line,re.S)\n" +
            "  if z: rows.append({'keys':json.loads(z.group(1)),'command':json.loads(z.group(2)),'label':json.loads(z.group(3))})\n" +
            "print(json.dumps(rows))"
        )]
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: {
                try { backend.bindsLoaded(JSON.parse(text)) } catch (error) { backend.bindsLoaded([]) }
            }
        }
    }

    Process {
        id: bindsWriter
        running: false
        stdout: StdioCollector { waitForEnd: true; onStreamFinished: backend.lastBindWrite = text.trim() }
        stderr: StdioCollector { waitForEnd: true; onStreamFinished: backend.lastBindWrite = text.trim() }
        onExited: {
            if (exitCode === 0) {
                backend.statusText = "Bind saved"
                backend.loadBinds()
                reloadTimer.restart()
            }
        }
    }

    Timer {
        id: reloadTimer
        interval: 350
        repeat: false
        onTriggered: reloadProcess.running = true
    }

    Process {
        id: reloadProcess
        command: ["hyprctl", "reload"]
        onExited: backend.statusText = "Bind saved · Hyprland reloaded"
    }
}
