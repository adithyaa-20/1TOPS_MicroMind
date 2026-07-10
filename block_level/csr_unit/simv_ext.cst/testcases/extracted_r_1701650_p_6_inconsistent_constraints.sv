class c_1701650_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701650_6;
    c_1701650_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzz100x0xz00101zz1110zxx0xz0xz00zxzxxxzzxxzzxzzxxzzxxxxzzxzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
