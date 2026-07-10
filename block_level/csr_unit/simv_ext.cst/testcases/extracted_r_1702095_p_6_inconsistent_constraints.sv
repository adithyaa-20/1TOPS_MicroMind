class c_1702095_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702095_6;
    c_1702095_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x1z0x1x1000z1x1000z0zz01zx1z000xzzzzxzxxxzzxxxxxxxzzzzxzxxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
