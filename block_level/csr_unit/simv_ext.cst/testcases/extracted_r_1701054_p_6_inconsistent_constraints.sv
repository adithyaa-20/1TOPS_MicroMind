class c_1701054_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701054_6;
    c_1701054_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0zzzz1zxx00zx1101zx1z1zx001zzx0zxzzxzzxxxxzzxxzzzxxxxzxxxzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
