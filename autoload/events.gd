extends Node

@warning_ignore("unused_signal")
signal fish_stored(fish: FishData)
@warning_ignore("unused_signal")
signal storage_changed(current: int, max_capacity: int)
@warning_ignore("unused_signal")
signal money_changed(new_amount: int)
@warning_ignore("unused_signal")
signal upgrade_purchased(branch: String, new_level: int)
