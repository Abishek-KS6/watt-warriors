import firebase_admin
from firebase_admin import credentials, firestore
import random
import time
from datetime import datetime

# Initialize Firebase
cred = credentials.Certificate('serviceAccountKey.json')
firebase_admin.initialize_app(cred)
db = firestore.client()

# Room configurations
ROOMS = {
    'lab_301': {
        'name': 'Lab 301',
        'base_kw': 4.2,
        'threshold': 5.0,
        'devices': 12,
    },
    'hall_b': {
        'name': 'Hall B',
        'base_kw': 3.1,
        'threshold': 5.0,
        'devices': 8,
    },
    'library': {
        'name': 'Library',
        'base_kw': 1.8,
        'threshold': 5.0,
        'devices': 6,
    },
}

def get_time_factor():
    """Simulate higher usage during peak hours"""
    hour = datetime.now().hour
    if 9 <= hour <= 12:   return 1.3  # Morning peak
    if 13 <= hour <= 17:  return 1.5  # Afternoon peak
    if 18 <= hour <= 20:  return 1.1  # Evening
    return 0.6                         # Night/off hours

def simulate_reading(base_kw):
    """Add random fluctuation to base value"""
    factor = get_time_factor()
    fluctuation = random.uniform(-0.3, 0.3)
    return round(base_kw * factor + fluctuation, 2)

def update_room(room_id, config, today_kwh):
    """Update a single room's data in Firestore"""
    current_kw  = simulate_reading(config['base_kw'])
    current_kw  = max(0.1, current_kw)  # Never negative
    usage_pct   = round(current_kw / config['threshold'], 2)
    usage_pct   = min(1.0, usage_pct)   # Cap at 100%

    status = 'High' if usage_pct >= 0.75 \
        else 'Mid' if usage_pct >= 0.50 \
        else 'Low'

    db.collection('rooms').document(room_id).set({
        'name':         config['name'],
        'currentKw':    current_kw,
        'todayKwh':     round(today_kwh, 1),
        'usagePercent': usage_pct,
        'status':       status,
        'deviceCount':  config['devices'],
        'lastUpdated':  firestore.SERVER_TIMESTAMP,
    }, merge=True)

    return current_kw, usage_pct, status

def update_campus_stats(total_kwh, active_rooms,
                        alert_count, live_kw=0):
    cost = round(total_kwh * 8.5, 0)
    db.collection('campus_stats').document('current').set({
        'totalKwh':     round(total_kwh, 0),
        'totalCostInr': int(cost),
        'activeRooms':  active_rooms,
        'alertCount':   alert_count,
        'liveKw':       round(live_kw, 1),
        'lastUpdated':  firestore.SERVER_TIMESTAMP,
    }, merge=True)

def check_and_create_alert(room_id, room_name,
                            usage_pct, status):
    """Auto-create alert if room exceeds threshold"""
    if usage_pct >= 0.85:
        alert_id = f'auto_{room_id}'
        db.collection('alerts').document(alert_id).set({
            'roomId':    room_id,
            'roomName':  room_name,
            'title':     f'{room_name} overconsumption',
            'subtitle':  f'{int(usage_pct*100)}% threshold · '
                         f'{datetime.now().strftime("%I:%M %p")}',
            'severity':  'critical',
            'resolved':  False,
            'timestamp': firestore.SERVER_TIMESTAMP,
        })
        return True
    elif usage_pct >= 0.65:
        alert_id = f'warn_{room_id}'
        db.collection('alerts').document(alert_id).set({
            'roomId':    room_id,
            'roomName':  room_name,
            'title':     f'{room_name} approaching limit',
            'subtitle':  f'{int(usage_pct*100)}% usage · '
                         f'{datetime.now().strftime("%I:%M %p")}',
            'severity':  'warning',
            'resolved':  False,
            'timestamp': firestore.SERVER_TIMESTAMP,
        })
        return True
    return False

def run_simulator():
    print("⚡ WattWarriors IoT Simulator Started!")
    print("   Pushing live sensor data to Firebase...")
    print("   Press Ctrl+C to stop\n")

    today_kwh = {
        'lab_301': 38.0,
        'hall_b':  28.0,
        'library': 16.0,
    }

    cycle = 0
    while True:
        cycle += 1
        print(f"--- Cycle {cycle} | "
              f"{datetime.now().strftime('%H:%M:%S')} ---")

        total_kw    = 0
        alert_count = 0

        for room_id, config in ROOMS.items():
            today_kwh[room_id] += random.uniform(0.01, 0.05)

            current_kw, usage_pct, status = update_room(
                room_id, config, today_kwh[room_id])

            total_kw += current_kw

            alerted = check_and_create_alert(
                room_id, config['name'],
                usage_pct, status)
            if alerted:
                alert_count += 1

            print(f"  {config['name']:12} | "
                  f"{current_kw:.1f} kW | "
                  f"{int(usage_pct*100)}% | "
                  f"{status}")

        # Fix: Calculate total kWh correctly
        total_kwh_sum = sum(today_kwh.values())
        
        # Update campus stats with correct values
        update_campus_stats(
            total_kwh_sum,
            len(ROOMS),
            alert_count,
            total_kw,  # add live total kW
        )

        print(f"  Campus Total: {total_kwh_sum:.0f} kWh | "
              f"Live: {total_kw:.1f} kW | "
              f"Alerts: {alert_count}\n")

        time.sleep(5)
if __name__ == '__main__':
    run_simulator()