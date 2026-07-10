class c_1700958_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700958_6;
    c_1700958_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z1z1x10zzxzxx0110z01zz1010000x0zxzzxxzzxxxzzxxxxzxxzxzxzxzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
