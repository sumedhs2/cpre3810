library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity tb_decoder_5_to_32 is
end tb_decoder_5_to_32;

architecture testbench of tb_decoder_5_to_32 is


  component decoder_5_to_32 is
    port(
      i_A  : in  std_logic_vector(4 downto 0);
      i_EN : in  std_logic;
      o_Y  : out std_logic_vector(31 downto 0)
    );
  end component;


  signal s_A  : std_logic_vector(4 downto 0)  := (others => '0');
  signal s_EN : std_logic;
  signal s_Y  : std_logic_vector(31 downto 0);

  -- Test duration
  constant c_DELAY : time := 10 ns;

begin


  DUT: decoder_5_to_32
    port map(
      i_A  => s_A,
      i_EN => s_EN,
      o_Y  => s_Y
    );


  P_TEST: process
  begin
    -- Test Case 1: Test with enable high
    s_EN <= '1';

    for i in 0 to 31 loop
      s_A <= std_logic_vector(to_unsigned(i, 5));
      wait for c_DELAY;
    end loop;

    wait for c_DELAY * 2; 

    -- Test Case 2: Test with enable low
    s_EN <= '0';
    report "Starting test with Enable = 0" severity note;
    for i in 0 to 31 loop
      s_A <= std_logic_vector(to_unsigned(i, 5));
      wait for c_DELAY;
    end loop;

    -- Test Case 3: Re-enable

    s_A <= "10101";
    wait for c_DELAY;
    s_EN <= '1';
    wait for c_DELAY;




  end process P_TEST;

end testbench;