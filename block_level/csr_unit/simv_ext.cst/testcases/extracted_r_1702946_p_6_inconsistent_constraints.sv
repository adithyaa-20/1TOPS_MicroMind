class c_1702946_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702946_6;
    c_1702946_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10z11zxxxx01zx0z0z0x1zz1zxx0010xzzzzzzzxxxzxzxzxzxzxxxzxxxzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
