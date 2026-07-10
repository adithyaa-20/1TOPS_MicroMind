class c_1703768_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703768_6;
    c_1703768_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx1x00xzzxxzxxxz1z1zzzx0101zz011xzzzxzzzxxzzzxxxzxxxzxzzzxzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
