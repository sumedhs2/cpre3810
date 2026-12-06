library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity tb_RISCV_processor_sw is
end entity tb_RISCV_processor_sw;

architecture behavioral of tb_RISCV_processor_sw is

    component RISCV_processor_SW is
        generic (N : integer := 32);
        port (
            iCLK, iRST, iInstLd : in std_logic;
            iInstAddr, iInstExt : in std_logic_vector(N-1 downto 0);
            oALUOut : out std_logic_vector(N-1 downto 0)
        );
    end component;

    signal s_CLK, s_RST, s_InstLd : std_logic := '0';
    signal s_InstAddr, s_InstExt, s_ALUOut : std_logic_vector(31 downto 0) := (others => '0');
    constant c_CLK_PERIOD : time := 10 ns;

begin

    uut: RISCV_processor_SW
        port map (
            iCLK => s_CLK, iRST => s_RST, iInstLd => s_InstLd,
            iInstAddr => s_InstAddr, iInstExt => s_InstExt,
            oALUOut => s_ALUOut
        );

    clk_proc: process
    begin
        s_CLK <= '0'; wait for c_CLK_PERIOD/2;
        s_CLK <= '1'; wait for c_CLK_PERIOD/2;
    end process;

    stim_proc: process
    begin
        -- Reset
        s_RST <= '1';
        wait for c_CLK_PERIOD;
        s_RST <= '0';
        s_InstLd <= '1';

        -- 1. ADDI x1, x0, 10
        s_InstExt <= x"00A00093";
        wait for c_CLK_PERIOD;

        -- 2. NOP (Software Bubble)
        s_InstExt <= x"00000013";
        wait for c_CLK_PERIOD;
        
        -- 3. NOP (Software Bubble)
        s_InstExt <= x"00000013";
        wait for c_CLK_PERIOD;
        
        -- 4. NOP (Software Bubble)
        s_InstExt <= x"00000013";
        wait for c_CLK_PERIOD;

        -- 5. ADDI x2, x0, 5
        s_InstExt <= x"00500113";
        wait for c_CLK_PERIOD;

        -- 6. NOP (Software Bubble)
        s_InstExt <= x"00000013";
        wait for c_CLK_PERIOD;

        -- 7. NOP (Software Bubble)
        s_InstExt <= x"00000013";
        wait for c_CLK_PERIOD;

        -- 8. NOP (Software Bubble)
        s_InstExt <= x"00000013";
        wait for c_CLK_PERIOD;

        -- 9. ADD x3, x1, x2 (Depends on x1, x2 - hazards handled by previous NOPs)
        s_InstExt <= x"002081B3";
        wait for c_CLK_PERIOD;
        
        -- 10. NOP (Fill pipeline)
        s_InstExt <= x"00000013";
        wait for c_CLK_PERIOD;

        s_InstLd <= '0';
        wait;
    end process;

end behavioral;