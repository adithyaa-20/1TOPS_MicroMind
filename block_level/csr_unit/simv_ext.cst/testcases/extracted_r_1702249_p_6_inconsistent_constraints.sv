class c_1702249_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702249_6;
    c_1702249_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xx000zzzzzx01xx0x0xzxxzx0zx1xz1zxzzzxzxzzzzxzzxzzxzxzxxzxzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
