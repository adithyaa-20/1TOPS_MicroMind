class c_1703339_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703339_6;
    c_1703339_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zxx00xz0x11110z00z1zzxxxz1xzx01xzzzxxxxxzzxxzxzxxxzxzzxzxzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
