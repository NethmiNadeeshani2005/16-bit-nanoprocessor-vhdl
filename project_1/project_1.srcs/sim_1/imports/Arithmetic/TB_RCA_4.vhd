library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_RCA_4 is
end TB_RCA_4;

architecture Behavioral of TB_RCA_4 is

    component RCA_4
        Port (
            A        : in  STD_LOGIC_VECTOR (3 downto 0);
            B        : in  STD_LOGIC_VECTOR (3 downto 0);
            C_in     : in  STD_LOGIC;
            S        : out STD_LOGIC_VECTOR (3 downto 0);
            C_out    : out STD_LOGIC;
            Overflow : out STD_LOGIC
        );
    end component;

    signal A_tb        : STD_LOGIC_VECTOR (3 downto 0) := (others => '0');
    signal B_tb        : STD_LOGIC_VECTOR (3 downto 0) := (others => '0');
    signal C_in_tb     : STD_LOGIC := '0';
    signal S_tb        : STD_LOGIC_VECTOR (3 downto 0);
    signal C_out_tb    : STD_LOGIC;
    signal Overflow_tb : STD_LOGIC;

begin

    UUT : RCA_4
        port map (
            A        => A_tb,
            B        => B_tb,
            C_in     => C_in_tb,
            S        => S_tb,
            C_out    => C_out_tb,
            Overflow => Overflow_tb
        );

    stim_proc : process
        variable a_u           : unsigned(3 downto 0);
        variable b_u           : unsigned(3 downto 0);
        variable expected_sum5 : unsigned(4 downto 0);
        variable expected_ovf  : STD_LOGIC;
    begin
        for c in 0 to 1 loop
            if c = 0 then
                C_in_tb <= '0';
            else
                C_in_tb <= '1';
            end if;

            for i in 0 to 15 loop
                for j in 0 to 15 loop
                    a_u  := to_unsigned(i, 4);
                    b_u  := to_unsigned(j, 4);
                    A_tb <= std_logic_vector(a_u);
                    B_tb <= std_logic_vector(b_u);
                    wait for 1 ns;

                    if c = 0 then
                        expected_sum5 := resize(a_u, 5) + resize(b_u, 5);
                    else
                        expected_sum5 := resize(a_u, 5) + resize(b_u, 5) + 1;
                    end if;

                    expected_ovf := (not (a_u(3) xor b_u(3))) and (a_u(3) xor expected_sum5(3));

                    assert (S_tb = std_logic_vector(expected_sum5(3 downto 0)) and
                            C_out_tb = expected_sum5(4) and
                            Overflow_tb = expected_ovf)
                        report "TB_RCA_4 failed for A=" & integer'image(i) &
                               " B=" & integer'image(j) &
                               " C_in=" & integer'image(c)
                        severity error;
                end loop;
            end loop;
        end loop;

        report "TB_RCA_4 completed successfully (512 cases)" severity note;
        wait;
    end process;

end Behavioral;
