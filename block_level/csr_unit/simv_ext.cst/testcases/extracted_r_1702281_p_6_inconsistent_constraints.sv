class c_1702281_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702281_6;
    c_1702281_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zx1xz1zxxxz0101zzz0z0zx111z0xx1zxzxxxxzxxxzxxxzzxxzzxzzzzzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
