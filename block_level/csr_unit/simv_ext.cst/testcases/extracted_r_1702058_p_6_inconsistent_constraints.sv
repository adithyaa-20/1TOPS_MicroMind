class c_1702058_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702058_6;
    c_1702058_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "101010z11xzzx0x00x11z000xzx01111zzzzxxzzxzxzxxxxxxxxxzxzzzzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
