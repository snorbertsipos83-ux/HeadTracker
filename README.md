# Fejkövető – telepítési útmutató

Az iPhone Face ID kamerája követi a fejed, az app Wi-Fin elküldi az adatokat a PC-n futó **opentracknek**, az pedig TrackIR-ként továbbadja a játéknak (pl. Le Mans Ultimate).

---

## 1. Az iPhone-os app (Mac + Xcode kell hozzá)

1. Xcode → **File → New → Project → iOS → App**
   - Product Name: `HeadTracker`
   - Interface: **SwiftUI**, Language: **Swift**
2. Töröld a létrejött `ContentView.swift` és `HeadTrackerApp.swift` fájlt, és húzd be helyettük ezt a 4 fájlt:
   - `HeadTrackerApp.swift`
   - `ContentView.swift`
   - `FaceTracker.swift`
   - `UDPSender.swift`
3. Kattints a projektre → **Target → Info** fül → a `+` jellel adj hozzá két sort:
   - **Privacy - Camera Usage Description** → `A fejed követéséhez kell a kamera.`
   - **Privacy - Local Network Usage Description** → `A fej helyzetét a PC-nek küldi Wi-Fin.`
4. **Signing & Capabilities** fül → Team: válaszd ki az Apple ID-dat.
5. Csatlakoztasd az iPhone-t, válaszd ki fent eszközként, és nyomd meg a ▶ gombot.
   - Ingyenes Apple ID-val az app 7 napig fut, utána újra fel kell tenni Xcode-ból.
6. Első indításkor engedélyezd a **kamerát** és a **helyi hálózatot**.

## 2. A PC (opentrack)

1. Töltsd le és telepítsd: **opentrack** (github.com/opentrack/opentrack → Releases).
2. Beállítás az opentrack főablakában:
   - **Input:** `UDP over network` → a 🔨 gombnál a port: **4242**
   - **Output:** `freetrack 2.0 Enhanced` (ez TrackIR-nek adja ki magát a játék felé)
   - **Filter:** `Accela` (simítja a remegést)
3. Nyomd meg a **Start** gombot.
4. Ha a Windows tűzfal rákérdez, engedélyezd az opentracket (**magánhálózaton**).
5. A PC IP-címét így találod meg: Start → `cmd` → írd be: `ipconfig` → **IPv4-cím** (pl. 192.168.1.23).

## 3. Indítás

1. A telefon és a PC legyen **ugyanazon a Wi-Fin / hálózaton**.
2. Az appban add meg a PC IP-címét, a port maradjon 4242, majd nyomj **Indítás**t.
3. Nézz egyenesen a monitorra, és nyomd meg a **Középre állítás** gombot.
4. Az opentrackben a kis 3D-s fejnek (polip) mozognia kell, ahogy mozgatod a fejed.
5. A Le Mans Ultimate beállításaiban kapcsold be a TrackIR / fejkövetés opciót, ha van ilyen, és indulhat a menet.

## 4. Finomhangolás

- **Fordítva mozog valamelyik irány?** opentrack → **Options → Output** → pipáld be az adott tengelynél az **Invert**et.
- **Érzékenység:** opentrack → **Mapping**. Állítsd be a görbét, hogy pl. 20°-os fejfordításból 90°-os nézet legyen a játékban. Közepére érdemes egy kis holtsávot tenni, hogy egyenesen előre nézve ne remegjen a kép.
- **Középre állítás menet közben:** opentrack → **Options → Shortcuts → Center** → tegyél rá egy gombot a button boxodról vagy a kormányról.
- **Ha csak forgatás kell:** a Mappingnél kikapcsolhatod az X/Y/Z elmozdulást.

## Hibaelhárítás

| Gond | Megoldás |
|---|---|
| Az opentrackben nem mozog semmi | Ugyanazon a hálózaton vannak? Jó az IP? A tűzfal engedi a 4242-es UDP portot? |
| „Nem látom az arcod” | A telefon nézzen szemből feléd, 40–80 cm-re, legyen elég fény. |
| Remeg a kép | Accela filter erősebbre, nagyobb holtsáv a Mappingnél. |
| Az app leáll, ha lezárod a telefont | Ez normális, a kamera csak előtérben megy. Az app maga nem engedi elaludni a kijelzőt. |
| Melegszik a telefon | Töltőn hagyva, de tok nélkül tartsd, és ne érje közvetlen napfény. |
