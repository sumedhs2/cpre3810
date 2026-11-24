library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity mux_32_to_1_32b is
  port(
    i_D   : in  std_logic_vector(1023 downto 0);
    i_SEL : in  std_logic_vector(4 downto 0);
    o_Y   : out std_logic_vector(31 downto 0)
  );
end mux_32_to_1_32b_flat;

architecture behavioral of mux_32_to_1_32b is
begin


  MUX_PROCESS: process(i_D, i_SEL)
  begin
 
    case to_integer(unsigned(i_SEL)) is
      when 0      => o_Y <= i_D(31 downto 0);
      when 1      => o_Y <= i_D(63 downto 32);
      when 2      => o_Y <= i_D(95 downto 64);
      when 3      => o_Y <= i_D(127 downto 96);
      when 4      => o_Y <= i_D(159 downto 128);
      when 5      => o_Y <= i_D(191 downto 160);
      when 6      => o_Y <= i_D(223 downto 192);
      when 7      => o_Y <= i_D(255 downto 224);
      when 8      => o_Y <= i_D(287 downto 256);
      when 9      => o_Y <= i_D(319 downto 288);
      when 10     => o_Y <= i_D(351 downto 320);
      when 11     => o_Y <= i_D(383 downto 352);
      when 12     => o_Y <= i_D(415 downto 384);
      when 13     => o_Y <= i_D(447 downto 416);
      when 14     => o_Y <= i_D(479 downto 448);
      when 15     => o_Y <= i_D(511 downto 480);
      when 16     => o_Y <= i_D(543 downto 512);
      when 17     => o_Y <= i_D(575 downto 544);
      when 18     => o_Y <= i_D(607 downto 576);
      when 19     => o_Y <= i_D(639 downto 608);
      when 20     => o_Y <= i_D(671 downto 640);
      when 21     => o_Y <= i_D(703 downto 672);
      when 22     => o_Y <= i_D(735 downto 704);
      when 23     => o_Y <= i_D(767 downto 736);
      when 24     => o_Y <= i_D(799 downto 768);
      when 25     => o_Y <= i_D(831 downto 800);
      when 26     => o_Y <= i_D(863 downto 832);
      when 27     => o_Y <= i_D(895 downto 864);
      when 28     => o_Y <= i_D(927 downto 896);
      when 29     => o_Y <= i_D(959 downto 928);
      when 30     => o_Y <= i_D(991 downto 960);
      when 31     => o_Y <= i_D(1023 downto 992);
      when others => o_Y <= (others => 'X'); 
    end case;
  end process MUX_PROCESS;

end behavioral;
