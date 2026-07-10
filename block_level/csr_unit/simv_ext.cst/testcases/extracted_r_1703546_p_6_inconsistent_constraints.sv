class c_1703546_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703546_6;
    c_1703546_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz1x1zz010xzxx00x0x1x0x0zx000zxxxxzzxxxzzzzzzzxzxzzzxxzxxzxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
