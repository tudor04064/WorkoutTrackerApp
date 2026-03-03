1. Short Description

The Workout Tracker App helps users log and manage their fitness progress.
Users can create exercises, record workout sessions, and track sets, reps, and weights.
The app works both online and offline, synchronizing data to a remote server when connected.


2. Domain Details

The Workout Tracker app manages three main entities: Exercise, WorkoutSession, and SetEntry.

a. Exercise – defines each movement (e.g., Bench Press, Squat) with fields such as id, name, muscleGroup, equipment, unit, and notes.

b.WorkoutSession – represents a single workout with id, date, title, location, notes, and a list of sets.

c.SetEntry – records a single effort inside a session, including id, exerciseId, reps, weight, and notes.

Relationships:
-A WorkoutSession contains many SetEntry records.
-Each SetEntry references one Exercise.


3. CRUD Operations
   
Create – add new exercises, sessions, or sets.
Read – view the exercise list, session history, and set details.
Update – edit exercise info, adjust reps/weights, or rename sessions.
Delete – remove exercises or sessions permanently.

5. Persistence Details
All workout data is stored locally in a database for offline access.
When the device reconnects, data automatically synchronizes with a remote REST API.
At least the Create, Read, and Update operations are persisted on both layers.

7. Offline Scenarios
The app remains fully usable offline:
-New workouts are saved locally and uploaded later.
-Users can still view and edit existing data.
-Changes sync automatically once a connection is available.

<img width="312" height="658" alt="image" src="https://github.com/user-attachments/assets/feeb23db-4ff5-4a6a-816d-48916e9788db" />
<img width="266" height="481" alt="image" src="https://github.com/user-attachments/assets/f2e5f1ba-3155-48ec-b6cc-fa2e65296703" />
<img width="281" height="625" alt="image" src="https://github.com/user-attachments/assets/8c5a1d85-1b9c-484f-ab1d-b6a8a600c3f5" />
<img width="277" height="614" alt="image" src="https://github.com/user-attachments/assets/04f236e9-5587-4685-ad53-cf195768142a" />
<img width="280" height="625" alt="image" src="https://github.com/user-attachments/assets/47ad5a7c-40e6-48d1-84bb-27100fd03198" />

