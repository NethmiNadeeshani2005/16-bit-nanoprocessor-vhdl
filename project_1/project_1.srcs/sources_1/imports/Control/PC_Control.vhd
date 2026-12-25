library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity PC_Control is
    Port (
        PC_Curr       : in  STD_LOGIC_VECTOR (2 downto 0);
        Branch_PC     : in  STD_LOGIC_VECTOR (2 downto 0);
        Branch_Offset : in  STD_LOGIC_VECTOR (2 downto 0);
        Branch_Taken  : in  STD_LOGIC;
        Jump_Taken    : in  STD_LOGIC;
        Jump_Addr     : in  STD_LOGIC_VECTOR (2 downto 0);
        PC_Seq        : out STD_LOGIC_VECTOR (2 downto 0);
        PC_Next       : out STD_LOGIC_VECTOR (2 downto 0)
    );
end PC_Control;

architecture Behavioral of PC_Control is
begin

    process (PC_Curr, Branch_PC, Branch_Offset, Branch_Taken, Jump_Taken, Jump_Addr)
        variable seq_u           : unsigned(2 downto 0);
        variable branch_target_u : unsigned(2 downto 0);
    begin
        seq_u           := unsigned(PC_Curr) + 1;
        branch_target_u := unsigned(Branch_PC) + 1 + unsigned(resize(signed(Branch_Offset), 3));

        PC_Seq <= std_logic_vector(seq_u);

        if Jump_Taken = '1' then
            PC_Next <= Jump_Addr;
        elsif Branch_Taken = '1' then
            PC_Next <= std_logic_vector(branch_target_u);
        else
            PC_Next <= std_logic_vector(seq_u);
        end if;
    end process;

end Behavioral;
