class c_1704968_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704968_6;
    c_1704968_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1z111x111xz10x1x11z01xx0101xxx0zzzxxxxxxxzxzzxxxxxzxzxxxzzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
