class c_1700123_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700123_6;
    c_1700123_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xxx10zxxzx00zxxx11x101xxxxz1zx0zzzzxxzzzzzzxzxzzzzzxzzxxzzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
