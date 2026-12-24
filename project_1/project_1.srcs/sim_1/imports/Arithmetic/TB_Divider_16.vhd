library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_Divider_16 is
end TB_Divider_16;

architecture Behavioral of TB_Divider_16 is

    component Divider_16
        Port (
            A        : in  STD_LOGIC_VECTOR (15 downto 0);
            B        : in  STD_LOGIC_VECTOR (15 downto 0);
            Q        : out STD_LOGIC_VECTOR (15 downto 0);
            Overflow : out STD_LOGIC;
            Zero     : out STD_LOGIC;
            Negative : out STD_LOGIC;
            Div_Zero : out STD_LOGIC
        );
    end component;

    signal A_tb        : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal B_tb        : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal Q_tb        : STD_LOGIC_VECTOR (15 downto 0);
    signal Overflow_tb : STD_LOGIC;
    signal Zero_tb     : STD_LOGIC;
    signal Negative_tb : STD_LOGIC;
    signal Div_Zero_tb : STD_LOGIC;

begin

    UUT : Divider_16
        port map (
            A        => A_tb,
            B        => B_tb,
            Q        => Q_tb,
            Overflow => Overflow_tb,
            Zero     => Zero_tb,
            Negative => Negative_tb,
            Div_Zero => Div_Zero_tb
        );

    stim_proc : process
        procedure check_case (
            a_val   : integer;
            b_val   : integer;
            exp_q   : STD_LOGIC_VECTOR (15 downto 0);
            exp_v   : STD_LOGIC;
            exp_z   : STD_LOGIC;
            exp_n   : STD_LOGIC;
            exp_dz  : STD_LOGIC;
            label_s : string
        ) is
        begin
            A_tb <= std_logic_vector(to_signed(a_val, 16));
            B_tb <= std_logic_vector(to_signed(b_val, 16));
            wait for 20 ns;
            assert (Q_tb = exp_q and
                    Overflow_tb = exp_v and
                    Zero_tb = exp_z and
                    Negative_tb = exp_n and
                    Div_Zero_tb = exp_dz)
                report "TB_Divider_16 failed: " & label_s
                severity error;
        end procedure;
    begin
        check_case(25, 4, std_logic_vector(to_signed(6, 16)), '0', '0', '0', '0', "25 / 4");
        check_case(25, -4, std_logic_vector(to_signed(-6, 16)), '0', '0', '1', '0', "25 / -4");
        check_case(-25, 4, std_logic_vector(to_signed(-6, 16)), '0', '0', '1', '0', "-25 / 4");
        check_case(-25, -4, std_logic_vector(to_signed(6, 16)), '0', '0', '0', '0', "-25 / -4");
        check_case(3, 5, x"0000", '0', '1', '0', '0', "3 / 5");
        check_case(-3, 5, x"0000", '0', '1', '0', '0', "-3 / 5");
        check_case(0, 7, x"0000", '0', '1', '0', '0', "0 / 7");
        check_case(0, -7, x"0000", '0', '1', '0', '0', "0 / -7");
        check_case(100, 0, x"0000", '0', '0', '0', '1', "100 / 0 divide by zero");
        check_case(0, 0, x"0000", '0', '0', '0', '1', "0 / 0 divide by zero");
        check_case(-32768, 2, std_logic_vector(to_signed(-16384, 16)), '0', '0', '1', '0', "-32768 / 2");
        check_case(-32768, 1, x"8000", '0', '0', '1', '0', "-32768 / 1");
        check_case(-32768, -1, x"8000", '1', '0', '1', '0', "-32768 / -1 overflow");

        report "TB_Divider_16 completed successfully" severity note;
        wait;
    end process;

end Behavioral;
