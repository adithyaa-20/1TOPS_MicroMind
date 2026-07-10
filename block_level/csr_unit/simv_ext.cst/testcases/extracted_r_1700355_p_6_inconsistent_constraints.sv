class c_1700355_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700355_6;
    c_1700355_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx0zx1xxx0x11xzz111z1x1x0z1x10x1xxxxxzzzzzzxzxxxzzzzxzzzzxxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
