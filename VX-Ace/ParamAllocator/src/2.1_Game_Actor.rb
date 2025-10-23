class Game_Actor < Game_Battler 
  attr_reader :param_plus_available
  
  alias _initialize initialize
  def initialize(actor_id)
    _initialize(actor_id)
    
    if !PARAM_ALLOCATOR_SHARED
      @param_plus_available ||= 0
    end
  end
  
  alias _level_up level_up
  def level_up
    _level_up
    gain_param_plus_item(PARAM_ALLOCATOR_AMOUNT)
  end

  alias _param_plus param_plus
  def param_plus(i, with_equipment = true)
    return _param_plus(i) if with_equipment
    @param_plus[i]
  end

  alias _use_item use_item
  def use_item(item)
    _use_item(item)
    use_reset_param_plus_item if item.id == 19
  end
  
  def gain_param_plus_item(amount)
    # Give 'param_plus' items to the player.
    item = $data_items[PARAM_ALLOCATOR_ITEM]
    $game_party.gain_item(item, amount)
    
    if !PARAM_ALLOCATOR_SHARED
      @param_plus_available += amount
    end
  end
  
  def use_param_plus_item(pid, value)
    add_param(pid, value)
    @param_plus_available -= value if !PARAM_ALLOCATOR_SHARED
    
    item = $data_items[PARAM_ALLOCATOR_ITEM]
    $game_party.lose_item(item, value)
  end

  def use_reset_param_plus_item
    sum = @param_plus.inject(0) {|sum, pts| sum + pts }
    gain_param_plus_item(sum)
    clear_param_plus
  end
end