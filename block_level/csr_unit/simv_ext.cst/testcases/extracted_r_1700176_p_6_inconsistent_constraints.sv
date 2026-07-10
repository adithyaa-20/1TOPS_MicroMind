class c_1700176_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700176_6;
    c_1700176_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1xz01xzxxz1x0011zx1xxz1010zx1xxzxzxzxxzzxzzzxxxxxxxxzzxxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
