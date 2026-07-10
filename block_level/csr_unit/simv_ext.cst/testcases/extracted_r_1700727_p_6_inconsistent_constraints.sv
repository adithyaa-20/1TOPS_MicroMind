class c_1700727_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700727_6;
    c_1700727_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01xzxz0110z00zxx1x1xx1xxx00zzxx0zxzzxxzzzxzxzxzzxzxxxxzxxzxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
