class Scene_Menu
  alias _create_command_window create_command_window
  def create_command_window
    _create_command_window
    @command_window.set_handler(:param_allocator, method(:command_personal))
  end

  def on_personal_ok
    case @command_window.current_symbol
    when :skill
      SceneManager.call(Scene_Skill)
    when :equip
      SceneManager.call(Scene_Equip)
    when :status
      SceneManager.call(Scene_Status)
    when :param_allocator
      SceneManager.call(Scene_ParamAllocator)
    end
  end
end