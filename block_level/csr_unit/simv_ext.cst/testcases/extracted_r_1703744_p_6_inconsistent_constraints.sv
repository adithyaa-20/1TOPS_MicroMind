class c_1703744_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703744_6;
    c_1703744_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10z10101011zz0xx111z10z01011x1xzzxxzzzxxzzzzxxxxxxzxxzxzzxxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
