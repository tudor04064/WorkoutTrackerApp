package com.example.myapplication.data

data class Exercise(
    val id: Int,
    var name: String,
    var muscleGroup: String,
    var equipment: String,
    var reps: Int,
    var weight: Double,
    var notes: String
)
