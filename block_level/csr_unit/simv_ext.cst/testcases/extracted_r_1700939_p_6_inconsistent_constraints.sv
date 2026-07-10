class c_1700939_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700939_6;
    c_1700939_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01xxx0z1z1xzx0x100z1zxz0x1zx1x00zxzxxxzxzzzzxxzxxzzxxxzzzxxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
