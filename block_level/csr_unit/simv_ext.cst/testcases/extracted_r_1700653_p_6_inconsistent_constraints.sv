class c_1700653_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700653_6;
    c_1700653_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01x1zx00110001x0z0x00x00x000011xxzxxxxzxxzzxzzzxxzzxxxzxxxxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
