class c_1700739_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700739_6;
    c_1700739_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx1xxxz00xxxx11zx1xx0xz1xxzx01z1zzxxxzzzzzzxxzzxxzzzzxzxzzxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
