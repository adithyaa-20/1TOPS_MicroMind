class c_1702421_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702421_6;
    c_1702421_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x1zzzxx11z1xxx1z1z1z000xxx010x1xxxzxxxxxzzxxzzxzxzzxzzzzxzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
