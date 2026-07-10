class c_1700292_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700292_6;
    c_1700292_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01xxx0x1000xzzzx11z110x1x11zxzx0xzzxxxxxxxzzxzxzzzzzxzxxzxzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
