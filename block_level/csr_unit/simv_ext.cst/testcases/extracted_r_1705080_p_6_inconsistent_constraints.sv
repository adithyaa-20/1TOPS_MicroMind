class c_1705080_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705080_6;
    c_1705080_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0x00x0xx01xzxzzx0z1zxxz0x00xzx1xzxzzxxxzxzxxzxxxzzxxxxzzzzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
