package com.arafat.mygp.data.model

import kotlinx.serialization.Serializable

@Serializable
data class OfferItem(
    val id: String,
    val title: String,
    val description: String,
    val discountTag: String,
    val packId: String? = null
)
