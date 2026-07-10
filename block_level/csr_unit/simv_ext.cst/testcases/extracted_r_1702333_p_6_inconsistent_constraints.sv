class c_1702333_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702333_6;
    c_1702333_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00x00101zzz110x0z0xz11111x1xxxz1zxzxxzxzxxxxzxxzzxzzxxxxzzxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
