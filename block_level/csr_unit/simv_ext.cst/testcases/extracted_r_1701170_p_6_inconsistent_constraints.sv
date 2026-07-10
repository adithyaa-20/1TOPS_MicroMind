class c_1701170_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701170_6;
    c_1701170_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1z01101z1zz1zx10x010x11z0xz000xzxxxzxxzzzxzzxxxzxzzxxzxxxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
