library IEEE;
use IEEE.std_logic_1164.all;

entity reg_IF_ID is
    port (
        i_CLK, i_RST : in std_logic;
        i_Flush      : in std_logic;
        i_Stall      : in std_logic; 
        i_PC, i_PC4, i_Inst : in std_logic_vector(31 downto 0);
        o_PC, o_PC4, o_Inst : out std_logic_vector(31 downto 0));
end entity reg_IF_ID;

architecture behavioral of reg_IF_ID is
begin
    process(i_CLK, i_RST)
    begin
        if i_RST = '1' then
            o_PC <= (others=>'0'); o_PC4 <= (others=>'0'); o_Inst <= (others=>'0');
        elsif rising_edge(i_CLK) then
            if i_Flush = '1' then
                o_Inst <= x"00000013"; o_PC <= (others=>'0'); o_PC4 <= (others=>'0');
            elsif i_Stall = '0' then -- Only update if NOT Stalled
                o_PC <= i_PC; o_PC4 <= i_PC4; o_Inst <= i_Inst;
            end if;
        end if;
    end process;
end architecture behavioral;

library IEEE;
use IEEE.std_logic_1164.all;

entity reg_ID_EX is
    port (
        i_CLK, i_RST : in std_logic;
        i_RegWrite, i_MemToReg, i_MemWrite, i_ALUSrc, i_ALUASel, i_WritePCSel, i_WriteLUI, i_Halt : in std_logic;
        i_ALUControl : in std_logic_vector(3 downto 0);
        i_PC, i_PC4, i_RD1, i_RD2, i_Imm : in std_logic_vector(31 downto 0);
        i_RdAddr : in std_logic_vector(4 downto 0);
        i_Rs1Addr, i_Rs2Addr : in std_logic_vector(4 downto 0);
        o_RegWrite, o_MemToReg, o_MemWrite, o_ALUSrc, o_ALUASel, o_WritePCSel, o_WriteLUI, o_Halt : out std_logic;
        o_ALUControl : out std_logic_vector(3 downto 0);
        o_PC, o_PC4, o_RD1, o_RD2, o_Imm : out std_logic_vector(31 downto 0);
        o_RdAddr : out std_logic_vector(4 downto 0);
        o_Rs1Addr, o_Rs2Addr : out std_logic_vector(4 downto 0));
end entity reg_ID_EX;

architecture behavioral of reg_ID_EX is
begin
    process(i_CLK, i_RST)
    begin
        if i_RST = '1' then
            o_RegWrite <= '0'; o_MemToReg <= '0'; o_MemWrite <= '0'; o_ALUSrc <= '0'; 
            o_ALUASel <= '0'; o_WritePCSel <= '0'; o_WriteLUI <= '0'; o_Halt <= '0';
            o_ALUControl <= (others=>'0'); o_PC <= (others=>'0'); o_PC4 <= (others=>'0'); 
            o_RD1 <= (others=>'0'); o_RD2 <= (others=>'0'); o_Imm <= (others=>'0'); o_RdAddr <= (others=>'0');
            o_Rs1Addr <= (others=>'0'); o_Rs2Addr <= (others=>'0');
        elsif rising_edge(i_CLK) then
            o_RegWrite <= i_RegWrite; o_MemToReg <= i_MemToReg; o_MemWrite <= i_MemWrite;
            o_ALUSrc <= i_ALUSrc; o_ALUASel <= i_ALUASel; o_WritePCSel <= i_WritePCSel;
            o_WriteLUI <= i_WriteLUI; o_Halt <= i_Halt; o_ALUControl <= i_ALUControl;
            o_PC <= i_PC; o_PC4 <= i_PC4; o_RD1 <= i_RD1; o_RD2 <= i_RD2; 
            o_Imm <= i_Imm; o_RdAddr <= i_RdAddr;
            o_Rs1Addr <= i_Rs1Addr; o_Rs2Addr <= i_Rs2Addr;
        end if;
    end process;
end architecture behavioral;

library IEEE;
use IEEE.std_logic_1164.all;

entity reg_EX_MEM is
    port (
        i_CLK, i_RST : in std_logic;
        i_RegWrite, i_MemToReg, i_MemWrite, i_WritePCSel, i_WriteLUI, i_Halt : in std_logic;
        i_PC4, i_ALUResult, i_WriteData : in std_logic_vector(31 downto 0);
        i_RdAddr : in std_logic_vector(4 downto 0);
        o_RegWrite, o_MemToReg, o_MemWrite, o_WritePCSel, o_WriteLUI, o_Halt : out std_logic;
        o_PC4, o_ALUResult, o_WriteData : out std_logic_vector(31 downto 0);
        o_RdAddr : out std_logic_vector(4 downto 0));
end entity reg_EX_MEM;

architecture behavioral of reg_EX_MEM is
begin
    process(i_CLK, i_RST)
    begin
        if i_RST = '1' then
            o_RegWrite <= '0'; o_MemToReg <= '0'; o_MemWrite <= '0'; 
            o_WritePCSel <= '0'; o_WriteLUI <= '0'; o_Halt <= '0';
            o_PC4 <= (others=>'0'); o_ALUResult <= (others=>'0'); 
            o_WriteData <= (others=>'0'); o_RdAddr <= (others=>'0');
        elsif rising_edge(i_CLK) then
            o_RegWrite <= i_RegWrite; o_MemToReg <= i_MemToReg; o_MemWrite <= i_MemWrite;
            o_WritePCSel <= i_WritePCSel; o_WriteLUI <= i_WriteLUI; o_Halt <= i_Halt;
            o_PC4 <= i_PC4; o_ALUResult <= i_ALUResult; 
            o_WriteData <= i_WriteData; o_RdAddr <= i_RdAddr;
        end if;
    end process;
end architecture behavioral;

library IEEE;
use IEEE.std_logic_1164.all;

entity reg_MEM_WB is
    port (
        i_CLK, i_RST : in std_logic;
        i_RegWrite, i_MemToReg, i_WritePCSel, i_WriteLUI, i_Halt : in std_logic;
        i_PC4, i_MemData, i_ALUResult : in std_logic_vector(31 downto 0);
        i_RdAddr : in std_logic_vector(4 downto 0);
        o_RegWrite, o_MemToReg, o_WritePCSel, o_WriteLUI, o_Halt : out std_logic;
        o_PC4, o_MemData, o_ALUResult : out std_logic_vector(31 downto 0);
        o_RdAddr : out std_logic_vector(4 downto 0));
end entity reg_MEM_WB;

architecture behavioral of reg_MEM_WB is
begin
    process(i_CLK, i_RST)
    begin
        if i_RST = '1' then
            o_RegWrite <= '0'; o_MemToReg <= '0'; o_WritePCSel <= '0'; 
            o_WriteLUI <= '0'; o_Halt <= '0';
            o_PC4 <= (others=>'0'); o_MemData <= (others=>'0'); 
            o_ALUResult <= (others=>'0'); o_RdAddr <= (others=>'0');
        elsif rising_edge(i_CLK) then
            o_RegWrite <= i_RegWrite; o_MemToReg <= i_MemToReg; o_WritePCSel <= i_WritePCSel;
            o_WriteLUI <= i_WriteLUI; o_Halt <= i_Halt;
            o_PC4 <= i_PC4; o_MemData <= i_MemData; 
            o_ALUResult <= i_ALUResult; o_RdAddr <= i_RdAddr;
        end if;
    end process;
end architecture behavioral;