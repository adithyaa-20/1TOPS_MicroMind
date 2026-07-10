class c_1702360_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702360_6;
    c_1702360_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xzzxz1xxx1zz1101x1x1z10111xxz11xxxzzxxzzzzzxzxzzxxzzzzxxzzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
