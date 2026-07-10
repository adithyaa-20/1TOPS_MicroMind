class c_1702651_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702651_6;
    c_1702651_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxxz0z1zxxzx00111xxx1z0x0xxz00xzxzzxzxzxxzxzzxzxzxzzxxxxzzxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
