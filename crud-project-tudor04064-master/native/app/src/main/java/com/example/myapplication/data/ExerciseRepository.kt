package com.example.myapplication.data

object ExerciseRepository {
    private var nextId = 3

    private val items = mutableListOf(
        Exercise(1, "Bench Press", "Chest", "Barbell", 8, 60.0, "Warm-up"),
        Exercise(2, "Squat", "Legs", "Barbell", 10, 80.0, "Focus on depth")
    )

    fun getAll(): List<Exercise> = items.toList()

    fun add(e: Exercise) {
        items.add(e.copy(id = nextId++))
    }

    fun update(e: Exercise) {
        val idx = items.indexOfFirst { it.id == e.id }
        if (idx >= 0) items[idx] = e
    }

    fun deleteById(id: Int) {
        items.removeAll { it.id == id }
    }

    fun getById(id: Int): Exercise? = items.firstOrNull { it.id == id }
}
