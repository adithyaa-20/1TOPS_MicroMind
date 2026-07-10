class c_1701887_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701887_6;
    c_1701887_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z01z100z1xx11011x01z00001zz10z0zxzzxzxzzxxzzxzzzxzzxxzzxzzzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
