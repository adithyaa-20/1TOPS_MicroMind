class c_1700279_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700279_6;
    c_1700279_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xzzxzzx1xxzz11zzx1zzz10z1zx1xx1xxxzxxxzzzxzxzxxxxxzxxxxzzzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
