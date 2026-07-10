class c_1702246_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702246_6;
    c_1702246_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xx1z1xz11100zx0zxzxz1zz00zzzx11zzzzxzxxzxzxxxxxzzzxxzxxxzzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
