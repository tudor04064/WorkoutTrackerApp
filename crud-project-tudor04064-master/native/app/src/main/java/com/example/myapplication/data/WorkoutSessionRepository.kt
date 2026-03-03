package com.example.myapplication.data

object WorkoutSessionRepository {
    private var nextId = 3
    private val items = mutableListOf(
        WorkoutSession(1, "2025-10-14", "Upper Body", "Campus Gym", 7, "Felt strong", "completed"),
        WorkoutSession(2, "2025-10-16", "Leg Day", "City Gym", 8, "Depth focus", "draft")
    )

    fun getAll(): List<WorkoutSession> = items.toList()
    fun add(ws: WorkoutSession) { items.add(ws.copy(id = nextId++)) }
    fun update(ws: WorkoutSession) { items.indexOfFirst { it.id == ws.id }.takeIf { it >= 0 }?.let { items[it] = ws } }
    fun deleteById(id: Int) { items.removeAll { it.id == id } }
    fun getById(id: Int): WorkoutSession? = items.firstOrNull { it.id == id }
}
