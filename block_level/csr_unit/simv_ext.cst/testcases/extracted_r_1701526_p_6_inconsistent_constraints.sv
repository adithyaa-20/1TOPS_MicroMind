class c_1701526_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701526_6;
    c_1701526_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01z01xz00z0101zx11zz1z1z0x01111xxzxzxzxzxzzxxzzxxxzxzxzxxxxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
