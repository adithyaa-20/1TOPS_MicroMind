class c_1701305_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701305_6;
    c_1701305_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10z1z1z0100xxxzz11x00z01xzzx1z10xzzzzxxxzxxzzzxxxzxzzzzzxzzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
