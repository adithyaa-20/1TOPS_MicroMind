class c_86_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_86_6;
    c_86_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z101x01z001z01001x11zx011zzx0111xxzzzzzzxxzxzxxxzxxxxxzxxxzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
