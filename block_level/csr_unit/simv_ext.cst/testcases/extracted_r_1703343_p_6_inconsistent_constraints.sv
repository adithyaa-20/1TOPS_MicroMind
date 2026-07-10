class c_1703343_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703343_6;
    c_1703343_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzz0zz11z10zxx01xx00111xxxz0xz01zxxzxzzxxzxzxzzzzxzzxxxxxxxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
