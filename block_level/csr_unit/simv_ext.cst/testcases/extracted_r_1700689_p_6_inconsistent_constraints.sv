class c_1700689_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700689_6;
    c_1700689_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxxx1xx1xxz0x0z00x11z100xzzz01xxzxzzzzzzzzzxxxzzzzzzzxzzxxzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
