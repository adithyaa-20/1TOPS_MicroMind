class c_1702705_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702705_6;
    c_1702705_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz01zxzxx0x01111100x01xzz10x00x1xzzzzzzxzxzxzzzzzxzzzzxzxzxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
