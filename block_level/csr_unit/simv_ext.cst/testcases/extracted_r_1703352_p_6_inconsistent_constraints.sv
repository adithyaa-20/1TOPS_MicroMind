class c_1703352_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703352_6;
    c_1703352_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1010z1xx00000zx11x00xz00x1xz0x1zxxzxxzzzzxxzxxzzxzzxzzzxxxzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
