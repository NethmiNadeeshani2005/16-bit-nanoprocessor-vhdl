library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_Status_Flags is
end TB_Status_Flags;

architecture Behavioral of TB_Status_Flags is

    component Status_Flags
        Port (
            Clk        : in  STD_LOGIC;
            Res        : in  STD_LOGIC;
            Flag_Write : in  STD_LOGIC;
            Z_In       : in  STD_LOGIC;
            N_In       : in  STD_LOGIC;
            V_In       : in  STD_LOGIC;
            C_In       : in  STD_LOGIC;
            DZ_In      : in  STD_LOGIC;
            Z_Out      : out STD_LOGIC;
            N_Out      : out STD_LOGIC;
            V_Out      : out STD_LOGIC;
            C_Out      : out STD_LOGIC;
            DZ_Out     : out STD_LOGIC
        );
    end component;

    constant CLK_PERIOD : time := 10 ns;

    signal Clk_tb        : STD_LOGIC := '0';
    signal Res_tb        : STD_LOGIC := '0';
    signal Flag_Write_tb : STD_LOGIC := '0';
    signal Z_In_tb       : STD_LOGIC := '0';
    signal N_In_tb       : STD_LOGIC := '0';
    signal V_In_tb       : STD_LOGIC := '0';
    signal C_In_tb       : STD_LOGIC := '0';
    signal DZ_In_tb      : STD_LOGIC := '0';
    signal Z_Out_tb      : STD_LOGIC;
    signal N_Out_tb      : STD_LOGIC;
    signal V_Out_tb      : STD_LOGIC;
    signal C_Out_tb      : STD_LOGIC;
    signal DZ_Out_tb     : STD_LOGIC;
    signal sim_done      : boolean := false;

begin

    UUT : Status_Flags
        port map (
            Clk        => Clk_tb,
            Res        => Res_tb,
            Flag_Write => Flag_Write_tb,
            Z_In       => Z_In_tb,
            N_In       => N_In_tb,
            V_In       => V_In_tb,
            C_In       => C_In_tb,
            DZ_In      => DZ_In_tb,
            Z_Out      => Z_Out_tb,
            N_Out      => N_Out_tb,
            V_Out      => V_Out_tb,
            C_Out      => C_Out_tb,
            DZ_Out     => DZ_Out_tb
        );

    clk_proc : process
    begin
        while not sim_done loop
            Clk_tb <= '0';
            wait for CLK_PERIOD / 2;
            Clk_tb <= '1';
            wait for CLK_PERIOD / 2;
        end loop;
        wait;
    end process;

    stim_proc : process
    begin
        Res_tb        <= '1';
        Flag_Write_tb <= '1';
        Z_In_tb       <= '1';
        N_In_tb       <= '1';
        V_In_tb       <= '1';
        C_In_tb       <= '1';
        DZ_In_tb      <= '1';
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (Z_Out_tb = '0' and N_Out_tb = '0' and V_Out_tb = '0' and
                C_Out_tb = '0' and DZ_Out_tb = '0')
            report "TB_Status_Flags failed: Reset did not clear flags"
            severity error;

        wait until falling_edge(Clk_tb);
        Res_tb        <= '0';
        Flag_Write_tb <= '1';
        Z_In_tb       <= '0';
        N_In_tb       <= '1';
        V_In_tb       <= '1';
        C_In_tb       <= '0';
        DZ_In_tb      <= '0';
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (Z_Out_tb = '0' and N_Out_tb = '1' and V_Out_tb = '1' and
                C_Out_tb = '0' and DZ_Out_tb = '0')
            report "TB_Status_Flags failed: Update on Flag_Write=1 failed"
            severity error;

        wait until falling_edge(Clk_tb);
        Flag_Write_tb <= '0';
        Z_In_tb       <= '1';
        N_In_tb       <= '0';
        V_In_tb       <= '0';
        C_In_tb       <= '1';
        DZ_In_tb      <= '1';
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (Z_Out_tb = '0' and N_Out_tb = '1' and V_Out_tb = '1' and
                C_Out_tb = '0' and DZ_Out_tb = '0')
            report "TB_Status_Flags failed: Flags changed when Flag_Write=0"
            severity error;

        wait until falling_edge(Clk_tb);
        Flag_Write_tb <= '1';
        Z_In_tb       <= '0';
        N_In_tb       <= '0';
        V_In_tb       <= '0';
        C_In_tb       <= '0';
        DZ_In_tb      <= '1';
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (DZ_Out_tb = '1' and Z_Out_tb = '0' and N_Out_tb = '0')
            report "TB_Status_Flags failed: DZ flag update failed"
            severity error;

        wait until falling_edge(Clk_tb);
        Res_tb        <= '1';
        Flag_Write_tb <= '0';
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (Z_Out_tb = '0' and N_Out_tb = '0' and V_Out_tb = '0' and
                C_Out_tb = '0' and DZ_Out_tb = '0')
            report "TB_Status_Flags failed: Final reset failed"
            severity error;

        sim_done <= true;
        report "TB_Status_Flags completed successfully" severity note;
        wait;
    end process;

end Behavioral;
