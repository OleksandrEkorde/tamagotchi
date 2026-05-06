# ANSI Кольори
GREEN = "\e[32m"
RED = "\e[31m"
YELLOW = "\e[33m"
BLUE = "\e[34m"
MAGENTA = "\e[35m"
CYAN = "\e[36m"
BOLD = "\e[1m"
RESET = "\e[0m"

class Tamagotchi
  attr_reader :name, :hunger, :energy, :happiness, :age, :alive

  def initialize(name)
    @name = name
    @hunger = 30     # 0..100 (0 - ситий, 100 - вмирає від голоду)
    @energy = 70     # 0..100 (100 - бадьорий, 0 - виснажений)
    @happiness = 70  # 0..100 (100 - щасливий, 0 - втікає)
    @age = 0
    @alive = true
    
    system("clear") || system("cls")
    puts "#{BOLD}#{CYAN}#{'=' * 40}#{RESET}"
    puts "#{BOLD}#{MAGENTA}🐣 #{@name} народився!#{RESET}"
    puts "#{BOLD}#{CYAN}#{'=' * 40}#{RESET}"
    display_pet
    display_stats
  end

  def feed
    if @hunger < 10
      puts "\n#{YELLOW}#{@name} не хоче їсти, він ситий!#{RESET}"
      return
    end
    puts "\n#{GREEN}Ви годуєте #{@name}... 🍎#{RESET}"
    @hunger -= 25
    @hunger = 0 if @hunger < 0
    @energy += 5
    @energy = 100 if @energy > 100
    tick
  end

  def play
    if @energy < 20
      puts "\n#{RED}#{@name} занадто втомлений, щоб гратися... 😴#{RESET}"
      return
    end
    puts "\n#{MAGENTA}Ви граєтесь з #{@name}! 🧸#{RESET}"
    @happiness += 30
    @happiness = 100 if @happiness > 100
    @energy -= 20
    @hunger += 15
    tick
  end

  def sleep
    if @energy > 90
      puts "\n#{YELLOW}#{@name} не хоче спати, він повний сил!#{RESET}"
      return
    end
    puts "\n#{BLUE}#{@name} лягає спати... 💤#{RESET}"
    @energy += 50
    @energy = 100 if @energy > 100
    @hunger += 20
    @happiness += 10
    @age += 1
    
    # Сон займає час
    2.times { tick(quiet: true) }
    puts "#{BOLD}#{BLUE}#{@name} прокинувся!#{RESET}"
    display_pet
    display_stats
  end

  def wait
    puts "\n#{CYAN}Час минає... ⏳#{RESET}"
    tick
  end

  def tick(quiet: false)
    return unless @alive

    @hunger += 10
    @energy -= 5
    @happiness -= 8
    
    # Випадкові події
    random_event if !quiet && rand(1..10) > 8

    check_status
    unless quiet || !@alive
      display_pet
      display_stats
    end
  end

  private

  def random_event
    events = [
      { msg: "Знайшов смаколик на підлозі! 🍭", hunger: -10, happiness: 5 },
      { msg: "Побачив метелика! 🦋", happiness: 15 },
      { msg: "Трішки засумував... 🌧️", happiness: -10 }
    ]
    event = events.sample
    puts "\n#{YELLOW}ПОДІЯ: #{event[:msg]}#{RESET}"
    @hunger += event[:hunger] if event[:hunger]
    @happiness += event[:happiness] if event[:happiness]
    
    @hunger = [[@hunger, 0].max, 100].min
    @happiness = [[@happiness, 0].max, 100].min
  end

  def check_status
    if @hunger >= 100
      puts "\n#{RED}#{BOLD}💀 #{@name} помер від голоду...#{RESET}"
      @alive = false
    elsif @energy <= 0
      puts "\n#{RED}#{BOLD}😵 #{@name} знепритомнів від утоми! Треба терміново спати.#{RESET}"
      @energy = 10
      @happiness -= 20
    elsif @happiness <= 0
      puts "\n#{RED}#{BOLD}🏃💨 #{@name} втік від вас, бо йому було занадто сумно...#{RESET}"
      @alive = false
    end
  end

  def display_pet
    # ASCII арт залежно від стану
    face = if @happiness > 70
             "(^▽^)"
           elsif @happiness > 30
             "(・_・)"
           else
             "(╯_╰)"
           end

    body = " /   \\ "
    feet = " m m "

    puts "\n"
    puts "   #{face}"
    puts "  #{body}"
    puts "   #{feet}"
  end

  def display_stats
    puts "\n#{BOLD}#{CYAN}Статус #{@name}:#{RESET}"
    print "Голод:    #{status_bar(@hunger, true)} (#{@hunger}/100)\n"
    print "Енергія:  #{status_bar(100 - @energy, true, reverse: true)} (#{@energy}/100)\n"
    print "Настрій:  #{status_bar(100 - @happiness, true, reverse: true)} (#{@happiness}/100)\n"
    puts "Вік:      #{@age} дн."
    puts "#{CYAN}#{'=' * 40}#{RESET}"
  end

  def status_bar(value, colorize, reverse: false)
    # reverse: true означає, що високе значення - це погано (для Енергії/Настрою ми інвертуємо)
    # Але тут простіше: передаємо "заповненість" шкали від 0 до 100
    # Для голоду: 100 - погано. Для енергії: 0 - погано.
    
    length = 10
    filled = (value / 10.0).round
    empty = length - filled
    
    bar = "[" + "#" * filled + "-" * empty + "]"
    
    if colorize
      # Визначаємо колір залежно від "поганості"
      # Для голоду value 100 - червоний
      # Для інвертованих (100 - енергія) value 100 теж червоний
      if value > 70
        RED + bar + RESET
      elsif value > 40
        YELLOW + bar + RESET
      else
        GREEN + bar + RESET
      end
    else
      bar
    end
  end
end

# Запуск гри
def start_game
  system("clear") || system("cls")
  puts "#{BOLD}#{MAGENTA}"
  puts "########################################"
  puts "#                                      #"
  puts "#        Т А М А Г О Ч І   V2.0        #"
  puts "#                                      #"
  puts "########################################"
  puts "#{RESET}"
  
  print "Як ви назвете свого улюбленця? "
  name = gets.chomp
  name = "Пухнастик" if name.empty?
  
  pet = Tamagotchi.new(name)

  while pet.alive
    puts "\nВиберіть дію:"
    puts "#{GREEN}1. Годувати#{RESET} | #{MAGENTA}2. Гратися#{RESET} | #{BLUE}3. Спати#{RESET} | #{CYAN}4. Чекати#{RESET} | #{RED}5. Вийти#{RESET}"
    print "Ваш вибір > "
    
    choice = gets.chomp.downcase

    case choice
    when '1', 'feed'
      pet.feed
    when '2', 'play'
      pet.play
    when '3', 'sleep'
      pet.sleep
    when '4', 'wait'
      pet.wait
    when '5', 'exit'
      puts "Бувай! 👋"
      break
    else
      puts "#{YELLOW}Невідома команда. Спробуйте ще раз.#{RESET}"
    end
  end

  puts "\n#{BOLD}Гра завершена. Дякуємо за гру!#{RESET}"
end

start_game

