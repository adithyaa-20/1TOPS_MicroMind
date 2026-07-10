class c_1702282_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702282_6;
    c_1702282_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00z0zz0z11xx0111z1zxz00x0110110xzzxxzzxxxxzxzzzzzxzzxzzzxzxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
