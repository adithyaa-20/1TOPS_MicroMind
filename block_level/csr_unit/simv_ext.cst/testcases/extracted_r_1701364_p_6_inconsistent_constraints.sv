class c_1701364_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701364_6;
    c_1701364_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz00zzzxz1x0101xxx1xzx0x0zxxx111xxxxzzzxxxzxxzzzzxzxzxzzxxzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
