class c_263_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_263_5;
    c_263_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x01z1zx1x1xxz0z1x0zz0xzxx11xz1z0xxxxxzxxxxxxzxzxxxxxxxxxzxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
