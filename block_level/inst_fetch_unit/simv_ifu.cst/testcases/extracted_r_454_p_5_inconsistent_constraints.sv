class c_454_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_454_5;
    c_454_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zz0z0zz00xzxz1x01z0z1x11100z00xxxxxxzzzzzzzzzzxzxzxxxzzxxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
