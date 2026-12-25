library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_Reg_Bank is
end TB_Reg_Bank;

architecture Behavioral of TB_Reg_Bank is

    component Reg_Bank
        Port (
            Write_Addr : in  STD_LOGIC_VECTOR (2 downto 0);
            WE         : in  STD_LOGIC;
            Clk        : in  STD_LOGIC;
            Res        : in  STD_LOGIC;
            D          : in  STD_LOGIC_VECTOR (15 downto 0);
            Q0         : out STD_LOGIC_VECTOR (15 downto 0);
            Q1         : out STD_LOGIC_VECTOR (15 downto 0);
            Q2         : out STD_LOGIC_VECTOR (15 downto 0);
            Q3         : out STD_LOGIC_VECTOR (15 downto 0);
            Q4         : out STD_LOGIC_VECTOR (15 downto 0);
            Q5         : out STD_LOGIC_VECTOR (15 downto 0);
            Q6         : out STD_LOGIC_VECTOR (15 downto 0);
            Q7         : out STD_LOGIC_VECTOR (15 downto 0)
        );
    end component;

    constant CLK_PERIOD : time := 10 ns;

    signal Write_Addr_tb : STD_LOGIC_VECTOR (2 downto 0) := "000";
    signal WE_tb         : STD_LOGIC := '0';
    signal Clk_tb        : STD_LOGIC := '0';
    signal Res_tb        : STD_LOGIC := '0';
    signal D_tb          : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal Q0_tb         : STD_LOGIC_VECTOR (15 downto 0);
    signal Q1_tb         : STD_LOGIC_VECTOR (15 downto 0);
    signal Q2_tb         : STD_LOGIC_VECTOR (15 downto 0);
    signal Q3_tb         : STD_LOGIC_VECTOR (15 downto 0);
    signal Q4_tb         : STD_LOGIC_VECTOR (15 downto 0);
    signal Q5_tb         : STD_LOGIC_VECTOR (15 downto 0);
    signal Q6_tb         : STD_LOGIC_VECTOR (15 downto 0);
    signal Q7_tb         : STD_LOGIC_VECTOR (15 downto 0);
    signal sim_done      : boolean := false;

begin

    UUT : Reg_Bank
        port map (
            Write_Addr => Write_Addr_tb,
            WE         => WE_tb,
            Clk        => Clk_tb,
            Res        => Res_tb,
            D          => D_tb,
            Q0         => Q0_tb,
            Q1         => Q1_tb,
            Q2         => Q2_tb,
            Q3         => Q3_tb,
            Q4         => Q4_tb,
            Q5         => Q5_tb,
            Q6         => Q6_tb,
            Q7         => Q7_tb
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
        procedure write_reg (
            addr   : integer;
            val    : STD_LOGIC_VECTOR (15 downto 0);
            we_val : STD_LOGIC
        ) is
        begin
            wait until falling_edge(Clk_tb);
            Write_Addr_tb <= std_logic_vector(to_unsigned(addr, 3));
            D_tb          <= val;
            WE_tb         <= we_val;
            wait until rising_edge(Clk_tb);
            wait for 1 ns;
        end procedure;
    begin
        Res_tb <= '1';
        WE_tb  <= '0';
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (Q0_tb = x"0000" and Q1_tb = x"0000" and Q2_tb = x"0000" and Q3_tb = x"0000" and
                Q4_tb = x"0000" and Q5_tb = x"0000" and Q6_tb = x"0000" and Q7_tb = x"0000")
            report "TB_Reg_Bank failed: Reset did not clear all registers"
            severity error;

        wait until falling_edge(Clk_tb);
        Res_tb <= '0';

        write_reg(0, x"BEEF", '1');
        assert (Q0_tb = x"0000")
            report "TB_Reg_Bank failed: Write to R0 was not ignored"
            severity error;

        write_reg(1, x"1111", '1');
        write_reg(2, x"2222", '1');
        write_reg(3, x"3333", '1');
        write_reg(4, x"4444", '1');
        write_reg(5, x"5555", '1');
        write_reg(6, x"6666", '1');
        write_reg(7, x"7777", '1');

        assert (Q0_tb = x"0000" and
                Q1_tb = x"1111" and
                Q2_tb = x"2222" and
                Q3_tb = x"3333" and
                Q4_tb = x"4444" and
                Q5_tb = x"5555" and
                Q6_tb = x"6666" and
                Q7_tb = x"7777")
            report "TB_Reg_Bank failed: Simultaneous register outputs mismatch"
            severity error;

        write_reg(3, x"FFFF", '0');
        assert (Q3_tb = x"3333")
            report "TB_Reg_Bank failed: R3 changed when WE=0"
            severity error;

        write_reg(5, x"CAFE", '1');
        assert (Q0_tb = x"0000" and Q5_tb = x"CAFE" and Q1_tb = x"1111" and Q7_tb = x"7777")
            report "TB_Reg_Bank failed: Overwrite of R5 corrupted other registers"
            severity error;

        wait until falling_edge(Clk_tb);
        Res_tb <= '1';
        WE_tb  <= '0';
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (Q0_tb = x"0000" and Q1_tb = x"0000" and Q2_tb = x"0000" and Q3_tb = x"0000" and
                Q4_tb = x"0000" and Q5_tb = x"0000" and Q6_tb = x"0000" and Q7_tb = x"0000")
            report "TB_Reg_Bank failed: Final reset did not clear all registers"
            severity error;

        sim_done <= true;
        report "TB_Reg_Bank completed successfully" severity note;
        wait;
    end process;

end Behavioral;
