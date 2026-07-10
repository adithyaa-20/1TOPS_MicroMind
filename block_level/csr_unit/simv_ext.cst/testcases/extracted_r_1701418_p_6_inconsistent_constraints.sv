class c_1701418_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701418_6;
    c_1701418_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11zzx0z1z10x11z110z010xz0z0xxxxzxxxxzzzxzxxxzzzzxzxxzzzzzxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
