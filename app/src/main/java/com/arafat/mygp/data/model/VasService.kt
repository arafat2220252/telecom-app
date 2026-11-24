package com.arafat.mygp.data.model

import kotlinx.serialization.Serializable

@Serializable
data class VasService(
    val id: String,
    val title: String,
    val description: String,
    val priceText: String,
    val category: String,
    val isActive: Boolean
)
