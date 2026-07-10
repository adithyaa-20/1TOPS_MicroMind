class c_1705036_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705036_6;
    c_1705036_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzzxz1111zzx00zxz0zx001010xzz10xxxzzzzxxxxzzzzzxzxxxxxzxzxzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
