class Window_MenuCommand < Window_Command
  alias _add_orignal_commands add_original_commands
  def add_original_commands
    _add_orignal_commands
    
    if PARAM_ALLOCATOR_SHARED
      # The command is only activated if the player has at least one 'param_plus' item.
      quantity = $game_party.item_number($data_items[PARAM_ALLOCATOR_ITEM])
    else
      # The command is only activated if an actor has at least one 'param_plus' item.
      quantity = $game_party.members.inject(0) {|sum, actor| sum + actor.param_plus_available }
    end
    
    command_enabled = quantity > 0
    add_command(PARAM_ALLOCATOR_MENU, :param_allocator, command_enabled)
  end
end