class c_1702839_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702839_6;
    c_1702839_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z0zz01z11z0x1z1zxzx00z0x1zx1zxxzzxxxzxxzxzxxzxxxzzzzzzxzxxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
