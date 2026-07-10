class c_1703034_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703034_6;
    c_1703034_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00x0xxxz010010x10z0x0x01z1z1100xxzxzxzxxxzxzxzxzxxzxxzxxxzzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
