class c_1702148_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702148_6;
    c_1702148_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10100100x0x11xxx01xzz0z0z1z00010xzxzzzzzzxzzxxzxzxzxzxzxxzxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
