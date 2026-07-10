class c_1701645_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701645_6;
    c_1701645_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zx0x1zz1xx0xxxx1x11zz0xx10010xxxzxxzxxxxxxxxxzzzxzzzxzzxzxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
