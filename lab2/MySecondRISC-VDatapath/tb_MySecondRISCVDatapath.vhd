
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_MySecondRISCVDatapath is
end tb_MySecondRISCVDatapath;

architecture test of tb_MySecondRISCVDatapath is

    component MySecondRISCVDatapath is
        port (
            i_CLK       : in std_logic;
            i_RST       : in std_logic;
            i_RegWrite  : in std_logic;
            i_ALUSrc    : in std_logic;
            i_nAdd_Sub  : in std_logic;
            i_MemWrite  : in std_logic;
            i_MemToReg  : in std_logic;
            i_rs1_addr  : in std_logic_vector(4 downto 0);
            i_rs2_addr  : in std_logic_vector(4 downto 0);
            i_rd_addr   : in std_logic_vector(4 downto 0);
            i_Imm_12    : in std_logic_vector(11 downto 0);
     
        );
    end component;


    signal s_CLK       : std_logic := '0';
    signal s_RST       : std_logic := '1'; 
    signal s_RegWrite  : std_logic := '0';
    signal s_ALUSrc    : std_logic := '0';
    signal s_nAdd_Sub  : std_logic := '0';
    signal s_MemWrite  : std_logic := '0';
    signal s_MemToReg  : std_logic := '0';
    signal s_rs1_addr  : std_logic_vector(4 downto 0) := (others => '0');
    signal s_rs2_addr  : std_logic_vector(4 downto 0) := (others => '0');
    signal s_rd_addr   : std_logic_vector(4 downto 0) := (others => '0');
    signal s_Imm_12    : std_logic_vector(11 downto 0) := (others => '0');


    constant C_CLK_PERIOD : time := 10 ns;

begin

    UUT : MySecondRISCVDatapath
        port map (
            i_CLK       => s_CLK,
            i_RST       => s_RST,
            i_RegWrite  => s_RegWrite,
            i_ALUSrc    => s_ALUSrc,
            i_nAdd_Sub  => s_nAdd_Sub,
            i_MemWrite  => s_MemWrite,
            i_MemToReg  => s_MemToReg,
            i_rs1_addr  => s_rs1_addr,
            i_rs2_addr  => s_rs2_addr,
            i_rd_addr   => s_rd_addr,
            i_Imm_12    => s_Imm_12,
      
        );


    clk_process : process
    begin
        while true loop
            s_CLK <= '0'; wait for C_CLK_PERIOD / 2;
            s_CLK <= '1'; wait for C_CLK_PERIOD / 2;
        end loop;
    end process;



stim_proc : process
begin
   

    wait for 2 * C_CLK_PERIOD;
    s_RST <= '0';
    wait for 1 * C_CLK_PERIOD;



    -- addi x25, zero, 0
    s_RegWrite <= '1'; s_ALUSrc <= '1'; s_MemToReg <= '0';
    s_rs1_addr <= (others => '0');
    s_rd_addr  <= std_logic_vector(to_unsigned(25, 5));
    s_Imm_12   <= std_logic_vector(to_unsigned(0, 12));
    wait until rising_edge(s_CLK);

    -- addi x26, zero, 256
    s_rd_addr  <= std_logic_vector(to_unsigned(26, 5));
    s_Imm_12   <= std_logic_vector(to_unsigned(256, 12));
    wait until rising_edge(s_CLK);

    -- addi x27, zero, 512
    s_rd_addr  <= std_logic_vector(to_unsigned(27, 5));
    s_Imm_12   <= std_logic_vector(to_unsigned(512, 12));
    wait until rising_edge(s_CLK);
    
    s_RegWrite <= '0'; s_ALUSrc <= '0'; 
    wait until rising_edge(s_CLK);



    -- lw x1, 0(x25)
    s_ALUSrc <= '1'; s_MemToReg <= '1'; s_RegWrite <= '0';
    s_rs1_addr <= std_logic_vector(to_unsigned(25, 5));
    s_Imm_12   <= std_logic_vector(to_unsigned(0, 12));
    s_rd_addr  <= std_logic_vector(to_unsigned(1, 5));
    wait until rising_edge(s_CLK);
    s_RegWrite <= '1';
    wait until rising_edge(s_CLK);
    s_RegWrite <= '0'; s_MemToReg <= '0';


    for i in 1 to 6 loop
        -- lw x2, offset(x25)
        s_ALUSrc <= '1'; s_MemToReg <= '1'; s_RegWrite <= '0';
        s_rs1_addr <= std_logic_vector(to_unsigned(25, 5));
        s_Imm_12   <= std_logic_vector(to_unsigned(i * 4, 12));
        s_rd_addr  <= std_logic_vector(to_unsigned(2, 5));
        wait until rising_edge(s_CLK);
        s_RegWrite <= '1';
        wait until rising_edge(s_CLK);
        s_RegWrite <= '0'; s_MemToReg <= '0';

        -- add x1, x1, x2
        s_ALUSrc <= '0'; s_RegWrite <= '1';
        s_rs1_addr <= std_logic_vector(to_unsigned(1, 5));
        s_rs2_addr <= std_logic_vector(to_unsigned(2, 5));
        s_rd_addr  <= std_logic_vector(to_unsigned(1, 5));
        wait until rising_edge(s_CLK);
        s_RegWrite <= '0';

        -- sw x1, offset(x26)
        if i < 6 then
            s_ALUSrc <= '1'; s_MemWrite <= '0';
            s_rs1_addr <= std_logic_vector(to_unsigned(26, 5));
            s_rs2_addr <= std_logic_vector(to_unsigned(1, 5));
            s_Imm_12   <= std_logic_vector(to_unsigned((i-1) * 4, 12));
            wait until rising_edge(s_CLK);
            s_MemWrite <= '1';
            wait until rising_edge(s_CLK);
            s_MemWrite <= '0';
        end if;
    end loop;
    
    -- sw x1, -4(x27)
    s_ALUSrc <= '1'; s_MemWrite <= '0';
    s_rs1_addr <= std_logic_vector(to_unsigned(27, 5));
    s_rs2_addr <= std_logic_vector(to_unsigned(1, 5));
    s_Imm_12   <= std_logic_vector(to_signed(-4, 12));
    wait until rising_edge(s_CLK);
    s_MemWrite <= '1';
    wait until rising_edge(s_CLK);
    s_MemWrite <= '0';

    --  sw x1, -4(x27)
    s_ALUSrc <= '1'; s_MemWrite <= '0';
    s_rs1_addr <= std_logic_vector(to_unsigned(27, 5));
    s_rs2_addr <= std_logic_vector(to_unsigned(1, 5));
    s_Imm_12   <= std_logic_vector(to_signed(-4, 12));
    wait until rising_edge(s_CLK);
    s_MemWrite <= '1';
    wait until rising_edge(s_CLK);
    s_MemWrite <= '0';

    wait until rising_edge(s_CLK);


    wait;
end process;

end test;
