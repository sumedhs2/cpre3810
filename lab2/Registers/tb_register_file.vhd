library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity tb_register_file is
end tb_register_file;

architecture testbench of tb_register_file is

  component register_file is
    port(
      i_CLK       : in  std_logic;
      i_RST       : in  std_logic;
      i_RegWrite  : in  std_logic;
      i_rs1_addr  : in  std_logic_vector(4 downto 0);
      i_rs2_addr  : in  std_logic_vector(4 downto 0);
      i_rd_addr   : in  std_logic_vector(4 downto 0);
      i_WriteData : in  std_logic_vector(31 downto 0);
      o_ReadData1 : out std_logic_vector(31 downto 0);
      o_ReadData2 : out std_logic_vector(31 downto 0)
    );
  end component;


  constant c_CLK_PER : time := 10 ns;
  signal s_CLK       : std_logic := '0';


  signal s_RST       : std_logic;
  signal s_RegWrite  : std_logic;
  signal s_rs1_addr  : std_logic_vector(4 downto 0);
  signal s_rs2_addr  : std_logic_vector(4 downto 0);
  signal s_rd_addr   : std_logic_vector(4 downto 0);
  signal s_WriteData : std_logic_vector(31 downto 0);
  signal s_ReadData1 : std_logic_vector(31 downto 0);
  signal s_ReadData2 : std_logic_vector(31 downto 0);

begin

  DUT: register_file
    port map(
      i_CLK       => s_CLK,       i_RST       => s_RST,
      i_RegWrite  => s_RegWrite,  i_rs1_addr  => s_rs1_addr,
      i_rs2_addr  => s_rs2_addr,  i_rd_addr   => s_rd_addr,
      i_WriteData => s_WriteData, o_ReadData1 => s_ReadData1,
      o_ReadData2 => s_ReadData2);


  P_CLK: process
  begin
    s_CLK <= '0'; wait for c_CLK_PER / 2;
    s_CLK <= '1'; wait for c_CLK_PER / 2;
  end process P_CLK;

  
  P_TEST: process
  begin
    -- 1. Reset
 
    s_RST <= '1';
    wait for c_CLK_PER;
    s_RST <= '0';
    wait for c_CLK_PER;

    -- 2. Write values to registers 1 through 5

    s_RegWrite <= '1';
    for i in 1 to 5 loop
      s_rd_addr   <= std_logic_vector(to_unsigned(i, 5));
      s_WriteData <= x"DEADBEE" & std_logic_vector(to_unsigned(i, 4));
      wait for c_CLK_PER;
    end loop;
    s_RegWrite <= '0';
    wait for c_CLK_PER;

    -- 3. Read back from registers 1 and 2, then 3 and 4

    s_rs1_addr <= std_logic_vector(to_unsigned(1, 5)); -- Read from R1
    s_rs2_addr <= std_logic_vector(to_unsigned(2, 5)); -- Read from R2
    wait for c_CLK_PER;
    s_rs1_addr <= std_logic_vector(to_unsigned(3, 5)); -- Read from R3
    s_rs2_addr <= std_logic_vector(to_unsigned(4, 5)); -- Read from R4
    wait for c_CLK_PER;

    -- 4. Test register zero: try to write to it, then read from it

    s_RegWrite <= '1';
    s_rd_addr   <= (others => '0');
    s_WriteData <= x"BADDF00D"; 
    wait for c_CLK_PER;
    s_RegWrite <= '0';

    s_rs1_addr <= std_logic_vector(to_unsigned(5, 5)); -- Read from R5
    s_rs2_addr <= (others => '0'); -- Read from R0
    wait for c_CLK_PER;


    wait;
  end process P_TEST;

end testbench;
