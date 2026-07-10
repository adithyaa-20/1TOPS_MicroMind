class c_1704012_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704012_6;
    c_1704012_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xzzz0zxzxzzx10z00zxxx11111z1zz1xxxzzxxxxxxzzzzxzzzzzxzxzzzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
