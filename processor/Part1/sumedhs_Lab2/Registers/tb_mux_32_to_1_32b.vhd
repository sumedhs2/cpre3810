library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity tb_mux_32_to_1_32b is
end tb_mux_32_to_1_32b;

architecture testbench of tb_mux_32_to_1_32b is


  component mux_32_to_1_32b is
    port(
      i_D   : in  std_logic_vector(1023 downto 0);
      i_SEL : in  std_logic_vector(4 downto 0);
      o_Y   : out std_logic_vector(31 downto 0)
    );
  end component;


  signal s_D   : std_logic_vector(1023 downto 0);
  signal s_SEL : std_logic_vector(4 downto 0) := (others => '0');
  signal s_Y   : std_logic_vector(31 downto 0);

  constant c_DELAY : time := 10 ns;

begin

  DUT: mux_32_to_1_32b
    port map(
      i_D   => s_D,
      i_SEL => s_SEL,
      o_Y   => s_Y
    );

  P_TEST: process
  begin

  
    for i in 0 to 31 loop
      s_D((i*32)+31 downto i*32) <= std_logic_vector(to_unsigned(i, 32));
    end loop;

    wait for c_DELAY;



    for i in 0 to 31 loop
      s_SEL <= std_logic_vector(to_unsigned(i, 5));
      wait for c_DELAY;
    end loop;


    wait;
  end process P_TEST;

end testbench;