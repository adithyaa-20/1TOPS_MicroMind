class c_1705074_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705074_6;
    c_1705074_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1zz0100z1xxxxx0z100xz1xxxx11z1xzzxzzzxxxzzzzxxzzxxxxxzzzxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
