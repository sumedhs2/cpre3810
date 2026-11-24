library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity tb_MyFirstRISCVDatapath is
end entity tb_MyFirstRISCVDatapath;

architecture testbench of tb_MyFirstRISCVDatapath is
    component MyFirstRISCVDatapath is port (i_CLK : in std_logic;
	i_RST : in std_logic;
	i_RegWrite : in std_logic;
	i_nAdd_Sub : in std_logic;
	i_ALUSrc : in std_logic;
	i_rs1_addr : in std_logic_vector(4 downto 0);
	i_rs2_addr : in std_logic_vector(4 downto 0);
	i_rd_addr : in std_logic_vector(4 downto 0);
	i_Imm : in std_logic_vector(31 downto 0));
	end component;
    constant c_CLK_PER : time := 10 ns;
    signal s_CLK : std_logic := '0'; signal s_RST, s_RegWrite, s_nAdd_Sub, s_ALUSrc : std_logic;
    signal s_rs1_addr, s_rs2_addr, s_rd_addr : std_logic_vector(4 downto 0);
    signal s_Imm : std_logic_vector(31 downto 0);
begin
    DUT: MyFirstRISCVDatapath port map (i_CLK => s_CLK,
										i_RST => s_RST,
										i_RegWrite => s_RegWrite,
										i_nAdd_Sub => s_nAdd_Sub,
										i_ALUSrc => s_ALUSrc,
										i_rs1_addr => s_rs1_addr,
										i_rs2_addr => s_rs2_addr,
										i_rd_addr => s_rd_addr,
										i_Imm => s_Imm);
    CLK_PROC:
		process begin s_CLK <= '0';
		wait for c_CLK_PER / 2;
		s_CLK <= '1'; 
		wait for c_CLK_PER / 2;
	end process;
    TEST_PROC: 
	process
    begin
        s_RST <= '1'; wait for c_CLK_PER; s_RST <= '0'; wait for c_CLK_PER;
        -- addi x1..x10
        s_nAdd_Sub <= '0'; s_ALUSrc <= '1'; s_RegWrite <= '1'; s_rs1_addr <= "00000";
        for i in 1 to 10 loop s_rd_addr <= std_logic_vector(to_unsigned(i, 5)); s_Imm <= std_logic_vector(to_signed(i, 32)); wait for c_CLK_PER; end loop;
        -- add/sub sequence
        s_ALUSrc <= '0';
        s_rs1_addr <= "00001"; s_rs2_addr <= "00010"; s_rd_addr <= "01011"; s_nAdd_Sub <= '0'; wait for c_CLK_PER; -- add x11, x1, x2
        s_rs1_addr <= "01011"; s_rs2_addr <= "00011"; s_rd_addr <= "01100"; s_nAdd_Sub <= '1'; wait for c_CLK_PER; -- sub x12, x11, x3
        s_rs1_addr <= "01100"; s_rs2_addr <= "00100"; s_rd_addr <= "01101"; s_nAdd_Sub <= '0'; wait for c_CLK_PER; -- add x13, x12, x4
        s_rs1_addr <= "01101"; s_rs2_addr <= "00101"; s_rd_addr <= "01110"; s_nAdd_Sub <= '1'; wait for c_CLK_PER; -- sub x14, x13, x5
        s_rs1_addr <= "01110"; s_rs2_addr <= "00110"; s_rd_addr <= "01111"; s_nAdd_Sub <= '0'; wait for c_CLK_PER; -- add x15, x14, x6
        s_rs1_addr <= "01111"; s_rs2_addr <= "00111"; s_rd_addr <= "10000"; s_nAdd_Sub <= '1'; wait for c_CLK_PER; -- sub x16, x15, x7
        s_rs1_addr <= "10000"; s_rs2_addr <= "01000"; s_rd_addr <= "10001"; s_nAdd_Sub <= '0'; wait for c_CLK_PER; -- add x17, x16, x8
        s_rs1_addr <= "10001"; s_rs2_addr <= "01001"; s_rd_addr <= "10010"; s_nAdd_Sub <= '1'; wait for c_CLK_PER; -- sub x18, x17, x9
		s_rs1_addr <= "10010"; s_rs2_addr <= "01010"; s_rd_addr <= "10011"; s_nAdd_Sub <= '0'; wait for c_CLK_PER;-- add x19, x18, x10
		s_rs1_addr <= "00000"; s_rd_addr <= "10100"; s_Imm <= std_logic_vector(to_signed(-35, 32)); s_ALUSrc <= '1'; s_nAdd_Sub <= '0'; wait for c_CLK_PER;-- addi x20, zero, -35
		s_rs1_addr <= "10011"; s_rs2_addr <= "10100"; s_rd_addr <= "10101"; s_ALUSrc <= '0'; wait for c_CLK_PER; -- add x21, x19, x20
        s_RegWrite <= '0'; wait;
    end process;
end architecture;