class c_1702204_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702204_6;
    c_1702204_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01zzz1z01zzz1x10x00zx0xzxzx1001zzzxxxxzzzzzzzxxzxzzzxxxzxzzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
